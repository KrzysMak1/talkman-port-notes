// SPDX-License-Identifier: Apache-2.0
#define _POSIX_C_SOURCE 200809L
#include <openssl/sha.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "efs_protocol.h"

enum { DCI_SUCCESS = 1001, DCI_MPSS = 2, MAX_ITEM = 4096, READ_SIZE = 1024 };
typedef void (*dci_response_cb)(unsigned char *, int, void *);

// Legacy ABI from the bundled AArch64 libdiag.so. The vendor library owns
// /dev/diag and the DCI session. The app does not switch the logging or USB mode.
extern bool Diag_LSM_Init(void *);
extern bool Diag_LSM_DeInit(void);
extern int diag_get_dci_support_list(uint16_t *);
extern int diag_register_dci_client(int *, uint16_t *, int, int *);
extern int diag_release_dci_client(int *);
extern int diag_send_dci_async_req(int, unsigned char *, int, unsigned char *, int,
                                  dci_response_cb, void *);

static struct {
    pthread_mutex_t lock;
    pthread_cond_t ready;
    uintptr_t sequence;
    size_t size;
    bool complete;
    uint8_t bytes[READ_SIZE + 32];
    uint8_t wire[2][READ_SIZE + 32];
} reply = {.lock = PTHREAD_MUTEX_INITIALIZER};

static uint32_t get32(const uint8_t *in)
{
    return (uint32_t)in[0] | ((uint32_t)in[1] << 8) | ((uint32_t)in[2] << 16)
           | ((uint32_t)in[3] << 24);
}

static void receive(unsigned char *bytes, int size, void *cookie)
{
    pthread_mutex_lock(&reply.lock);
    if ((uintptr_t)cookie == reply.sequence && !reply.complete) {
        reply.size = 0;
        if (size > 0 && (size_t)size <= sizeof(reply.bytes)) {
            reply.size = (size_t)size;
            memcpy(reply.bytes, bytes, reply.size);
        }
        reply.complete = true;
        pthread_cond_signal(&reply.ready);
    }
    pthread_mutex_unlock(&reply.lock);
}

// Caller stops on a transport error. At most one extra request (CLOSE) can
// follow a timeout, using the other wire buffer so the late reply is isolated.
static int exchange(int client, unsigned subsys, unsigned op, const char *path,
                    uint32_t fd, uint32_t count, uint32_t offset,
                    uint8_t result[static READ_SIZE + 32], size_t *size)
{
    uint8_t packet[256];
    size_t length = efs_request(packet, subsys, op, path, fd, count, offset);
    if (!length)
        return -1;
    struct timespec deadline;
    if (clock_gettime(CLOCK_MONOTONIC, &deadline))
        return -1;
    deadline.tv_sec += 3;

    pthread_mutex_lock(&reply.lock);
    uintptr_t sequence = ++reply.sequence;
    reply.complete = false;
    pthread_mutex_unlock(&reply.lock);

    // Sole transmit call. efs_request supplies the complete fixed-format frame.
    uint8_t *wire = reply.wire[sequence % 2];
    int rc = diag_send_dci_async_req(client, packet, (int)length, wire, (int)sizeof(reply.wire[0]),
                                     receive, (void *)sequence);
    if (rc != DCI_SUCCESS) {
        printf("  dci_send_rc=%d op=%u\n", rc, op);
        return -1;
    }

    pthread_mutex_lock(&reply.lock);
    rc = 0;
    while (!reply.complete && rc == 0)
        rc = pthread_cond_timedwait(&reply.ready, &reply.lock, &deadline);
    *size = reply.complete ? reply.size : 0;
    memcpy(result, reply.bytes, *size);
    pthread_mutex_unlock(&reply.lock);
    if (*size < 4 || memcmp(result, packet, 4)) {
        printf("  no_matching_reply op=%u wait_rc=%d\n", op, rc);
        return -1;
    }
    return 0;
}

static int read_open_item(int client, unsigned sub, uint32_t fd, uint32_t length, uint8_t *data)
{
    uint8_t result[READ_SIZE + 32];
    size_t size;
    uint32_t offset = 0;
    int status = 0;
    while (offset < length) {
        uint32_t want = length - offset;
        if (want > READ_SIZE)
            want = READ_SIZE;
        status = exchange(client, sub, EFS_READ, NULL, fd, want, offset, result, &size);
        if (status || size < 20 || get32(result + 4) != fd || get32(result + 8) != offset) {
            status = -1;
            break;
        }
        uint32_t got = get32(result + 12);
        uint32_t error = get32(result + 16);
        if (error || got == 0 || got > want || size != 20 + got) {
            printf("  read_failed errno=%u\n", error);
            status = error ? 1 : -1;
            break;
        }
        memcpy(data + offset, result + 20, got);
        offset += got;
    }
    if (exchange(client, sub, EFS_CLOSE, NULL, fd, 0, 0, result, &size) ||
        size != 8 || get32(result + 4) != 0) {
        puts("  close_failed");
        return -1;
    }
    return status;
}

static int show_item(int client, unsigned sub, const char *path)
{
    printf("EFS path=%s\n", path);
    uint8_t result[READ_SIZE + 32];
    size_t size;
    if (exchange(client, sub, EFS_STAT, path, 0, 0, 0, result, &size) || size != 32)
        return -1;
    uint32_t error = get32(result + 4);
    if (error) {
        printf("  state=%s stat_errno=%u\n", error == 2 ? "absent" : "unknown", error);
        return error == 2 ? 0 : 1;
    }
    uint32_t mode = get32(result + 8) & 0170000u;
    uint32_t length = get32(result + 12);
    if ((mode != 0100000u && mode != 0160000u) || length > MAX_ITEM) {
        printf("  state=unknown unsupported_file_type=%o size=%u\n", mode, length);
        return 1;
    }
    if (exchange(client, sub, EFS_OPEN, path, 0, 0, 0, result, &size) || size != 12)
        return -1;
    error = get32(result + 8);
    if (error) {
        printf("  state=unknown open_errno=%u\n", error);
        return 1;
    }
    uint32_t fd = get32(result + 4);
    if (fd > INT32_MAX)
        return -1;
    uint8_t data[MAX_ITEM];
    int rc = read_open_item(client, sub, fd, length, data);
    if (rc)
        return rc;
    uint8_t digest[SHA256_DIGEST_LENGTH];
    SHA256(data, length, digest);
    printf("  state=present bytes=%u leading_07=%u sha256=", length,
           (unsigned)(length > 0 && data[0] == 7));
    for (size_t i = 0; i < sizeof(digest); ++i)
        printf("%02x", digest[i]);
    if ((length == 1 || (length == 2 && data[0] == 7)) &&
        (!strcmp(path, efs_paths[0]) ||
        !strcmp(path, "/nv/item_files/ims/ims_operation_mode") ||
        !strcmp(path, "/nv/item_files/modem/mmode/voice_domain_pref") ||
        !strcmp(path, "/nv/item_files/modem/mmode/sms_domain_pref") ||
        !strcmp(path, "/nv/item_files/modem/mmode/ue_usage_setting") ||
        !strcmp(path, "/nv/item_files/modem/mmode/supplement_service_domain_pref"))) {
        fputs(" value=", stdout);
        for (uint32_t i = 0; i < length; ++i)
            printf("%02x", data[i]);
    }
    putchar('\n');
    return 0;
}

int main(int argc, char **argv)
{
    if (argc != 3 || (strcmp(argv[1], "--probe") && strcmp(argv[1], "--all")) ||
        (strcmp(argv[2], "19") && strcmp(argv[2], "62"))) {
        fputs("Usage: talkman-efs-read {--probe|--all} {19|62}\n", stderr);
        return 2;
    }
    const unsigned subsystem = (unsigned)atoi(argv[2]);
    const bool all = !strcmp(argv[1], "--all");
    setvbuf(stdout, NULL, _IOLBF, 0);
    pthread_condattr_t attr;
    if (pthread_condattr_init(&attr))
        return 2;
    int rc = pthread_condattr_setclock(&attr, CLOCK_MONOTONIC);
    if (rc == 0)
        rc = pthread_cond_init(&reply.ready, &attr);
    pthread_condattr_destroy(&attr);
    if (rc)
        return 2;

    if (!Diag_LSM_Init(NULL)) {
        puts("diag_lsm_init_failed");
        return 1;
    }
    uint16_t peripherals = 0;
    rc = diag_get_dci_support_list(&peripherals);
    printf("dci_support_rc=%d mask=0x%04x subsystem=%u\n", rc, peripherals, subsystem);

    int failed = 1;
    if (rc == DCI_SUCCESS && (peripherals & DCI_MPSS)) {
        uint16_t modem = DCI_MPSS;
        int client = -1, signal_number = 0;
        rc = diag_register_dci_client(&client, &modem, 0, &signal_number);
        printf("dci_register_rc=%d\n", rc);
        if (rc == DCI_SUCCESS && client >= 0) {
            failed = 0;
            for (size_t i = 0; efs_paths[i] && (all || i == 0); ++i) {
                rc = show_item(client, subsystem, efs_paths[i]);
                failed |= rc != 0;
                if (rc < 0)
                    break;
            }
            rc = diag_release_dci_client(&client);
            printf("dci_release_rc=%d\n", rc);
            failed |= rc != DCI_SUCCESS;
        }
    }
    if (!Diag_LSM_DeInit()) {
        puts("diag_lsm_deinit_failed");
        failed = 1;
    }
    return failed;
}
