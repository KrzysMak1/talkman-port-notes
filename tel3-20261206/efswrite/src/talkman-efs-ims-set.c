// SPDX-License-Identifier: Apache-2.0
#define _POSIX_C_SOURCE 200809L
#include <fcntl.h>
#include <openssl/sha.h>
#include <pthread.h>
#include <stdio.h>
#include <string.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <time.h>
#include <unistd.h>
#ifdef __ANDROID__
#include <sys/system_properties.h>
#else
// The host replay supplies this Bionic function with the other fake imports.
extern int __system_property_get(const char *, char *);
#define PROP_VALUE_MAX 92
#endif
#include "efs_protocol.h"

#ifndef TALKMAN_LOCK_PATH
#define TALKMAN_LOCK_PATH "/data/local/tmp/.talkman-efs-ims-set.lock"
#endif

enum { DCI_SUCCESS = 1001, DCI_MPSS = 2, MAX_REQUESTS = 128, RESPONSE_SIZE = 64 };
enum { OPERATION_FAILED = 1, INVOCATION_FAILED = 2, STATE_UNVERIFIED = 3 };
typedef void (*dci_response_cb)(unsigned char *, int, void *);

extern bool Diag_LSM_Init(void *);
extern bool Diag_LSM_DeInit(void);
extern int diag_get_dci_support_list(uint16_t *);
extern int diag_register_dci_client(int *, uint16_t *, int, int *);
extern int diag_release_dci_client(int *);
extern int diag_send_dci_async_req(int, unsigned char *, int, unsigned char *, int,
                                  dci_response_cb, void *);

struct session {
    int client;
    enum efs_mode mode;
    bool with_opmode;
};

struct file_state {
    enum efs_type type;
    uint32_t size;
    uint8_t value;
    bool stat_ok;
    bool read_ok;
};

static const char write_property[] = "debug.talkman.efs_ims_write";

// Keep separate request and response storage until DCI teardown. A callback
// for a timed-out request may still arrive while we read back or roll back.
static struct {
    pthread_mutex_t lock;
    pthread_cond_t ready;
    uintptr_t sequence;
    size_t size;
    bool complete;
    uint8_t bytes[RESPONSE_SIZE];
    struct {
        uint8_t packet[256];
        uint8_t wire[RESPONSE_SIZE];
    } slots[MAX_REQUESTS];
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
        if (bytes && size > 0 && (size_t)size <= sizeof(reply.bytes)) {
            reply.size = (size_t)size;
            memcpy(reply.bytes, bytes, reply.size);
        }
        reply.complete = true;
        pthread_cond_signal(&reply.ready);
    }
    pthread_mutex_unlock(&reply.lock);
}

static void protocol_error(struct efs_request request, const char *error, long code)
{
    printf("{\"event\":\"protocol_error\",\"path\":\"%s\",\"op\":%u,"
           "\"error\":\"%s\",\"code\":%ld}\n",
           ims_items[request.item].path, request.op, error, code);
}

static bool exchange(const struct session *session, struct efs_request request,
                     uint8_t result[static RESPONSE_SIZE], size_t *size)
{
    if (reply.sequence >= MAX_REQUESTS)
        return false;
    uint8_t *packet = reply.slots[reply.sequence].packet;
    uint8_t *wire = reply.slots[reply.sequence].wire;
    size_t length = efs_request(packet, session->mode, session->with_opmode, request);
    struct timespec deadline;
    if (!length || clock_gettime(CLOCK_MONOTONIC, &deadline))
        return false;

    deadline.tv_sec += 3;
    pthread_mutex_lock(&reply.lock);
    uintptr_t sequence = ++reply.sequence;
    reply.complete = false;
    pthread_mutex_unlock(&reply.lock);
    int rc = diag_send_dci_async_req(session->client, packet, (int)length,
                                     wire, RESPONSE_SIZE, receive, (void *)sequence);
    if (rc != DCI_SUCCESS) {
        protocol_error(request, "dci_send", rc);
        return false;
    }

    pthread_mutex_lock(&reply.lock);
    rc = 0;
    while (!reply.complete && rc == 0)
        rc = pthread_cond_timedwait(&reply.ready, &reply.lock, &deadline);
    *size = reply.complete ? reply.size : 0;
    memcpy(result, reply.bytes, *size);
    pthread_mutex_unlock(&reply.lock);
    if (*size < 4 || memcmp(result, packet, 4)) {
        protocol_error(request, "no_matching_reply", rc);
        return false;
    }
    return true;
}

static bool check_reply(struct efs_request request, const uint8_t *result, size_t actual,
                        size_t expected, size_t errno_offset)
{
    if (actual != expected) {
        protocol_error(request, "reply_length", (long)actual);
        return false;
    }
    uint32_t error = get32(result + errno_offset);
    if (error) {
        protocol_error(request, "efs_errno", (long)error);
        return false;
    }
    return true;
}

static bool open_item(const struct session *session, size_t index,
                      const uint8_t *write_value, uint32_t *fd)
{
    struct efs_request request = {.op = EFS_OPEN, .item = index, .payload = write_value};
    if (write_value) {
        request.type = EFS_REGULAR;
        request.size = 1;
    }
    uint8_t result[RESPONSE_SIZE];
    size_t size;
    if (!exchange(session, request, result, &size) ||
        !check_reply(request, result, size, 12, 8))
        return false;
    *fd = get32(result + 4);
    if (*fd > INT32_MAX) {
        protocol_error(request, "bad_fd", (long)*fd);
        return false;
    }
    return true;
}

static bool close_item(const struct session *session, size_t index, uint32_t fd)
{
    struct efs_request request = {.op = EFS_CLOSE, .item = index, .fd = fd};
    uint8_t result[RESPONSE_SIZE];
    size_t size;
    return exchange(session, request, result, &size) &&
           check_reply(request, result, size, 8, 4);
}

static bool read_item(const struct session *session, size_t index, bool allow_empty,
                      struct file_state *state)
{
    struct efs_request request = {.op = EFS_STAT, .item = index};
    uint8_t result[RESPONSE_SIZE];
    size_t size;
    *state = (struct file_state){0};
    if (!exchange(session, request, result, &size) ||
        !check_reply(request, result, size, 32, 4))
        return false;

    state->stat_ok = true;
    state->type = get32(result + 8) & 0170000u;
    state->size = get32(result + 12);
    if ((state->type != EFS_REGULAR && state->type != EFS_ITEM) ||
        (state->size != 1 && !(allow_empty && state->type == EFS_REGULAR && !state->size)))
        return false;

    uint32_t fd;
    if (!open_item(session, index, NULL, &fd))
        return false;
    request.op = EFS_READ;
    request.fd = fd;
    bool ok = exchange(session, request, result, &size);
    if (ok) {
        size_t expected = size == 20 && get32(result + 16) ? 20 : 20 + state->size;
        ok = check_reply(request, result, size, expected, 16);
    }
    if (ok && (size != 20 + state->size || get32(result + 4) != fd || get32(result + 8) != 0 ||
               get32(result + 12) != state->size)) {
        protocol_error(request, "readback_fields", 0);
        ok = false;
    }
    if (ok && state->size == 1) {
        state->value = result[20];
        state->read_ok = true;
    }
    bool closed = close_item(session, index, fd);
    return ok && closed;
}

static void log_state(const char *event, size_t index, const struct file_state *state)
{
    const struct ims_item *item = &ims_items[index];
    printf("{\"event\":\"%s\",\"path\":\"%s\",\"old\":\"%02x\",\"new\":\"%02x\",",
           event, item->path, (unsigned)item->old_value, (unsigned)item->new_value);
    if (state->stat_ok) {
        printf("\"type\":\"%06o\",\"bytes\":%u,", (unsigned)state->type,
               (unsigned)state->size);
    } else {
        fputs("\"type\":null,\"bytes\":null,", stdout);
    }
    if (!state->read_ok) {
        puts("\"readback\":null,\"sha256\":null}");
        return;
    }
    uint8_t digest[SHA256_DIGEST_LENGTH];
    SHA256(&state->value, 1, digest);
    printf("\"readback\":\"%02x\",\"sha256\":\"", (unsigned)state->value);
    for (size_t i = 0; i < sizeof(digest); ++i)
        printf("%02x", (unsigned)digest[i]);
    puts("\"}");
}

static bool write_item(const struct session *session, size_t index, enum efs_type type,
                       uint8_t value)
{
    uint8_t result[RESPONSE_SIZE];
    size_t size;
    struct efs_request request = {.item = index, .type = type, .payload = &value, .size = 1};
    if (type == EFS_ITEM) {
        request.op = EFS_PUT;
        if (!exchange(session, request, result, &size) ||
            !check_reply(request, result, size, 10, 6))
            return false;
        if (result[4] || result[5]) {
            protocol_error(request, "put_sequence", result[4] | (result[5] << 8));
            return false;
        }
        return true;
    }

    uint32_t fd;
    if (type != EFS_REGULAR || !open_item(session, index, &value, &fd))
        return false;
    request.op = EFS_WRITE;
    request.fd = fd;
    bool ok = exchange(session, request, result, &size) &&
              check_reply(request, result, size, 20, 16);
    if (ok && (get32(result + 4) != fd || get32(result + 8) != 0 ||
               get32(result + 12) != 1)) {
        protocol_error(request, "write_reply_fields", 0);
        ok = false;
    }
    bool closed = close_item(session, index, fd);
    return ok && closed;
}

static bool verify(const struct session *session, size_t index, enum efs_type type,
                   uint8_t target, const char *event)
{
    struct file_state state;
    bool ok = read_item(session, index, false, &state);
    log_state(event, index, &state);
    return ok && state.type == type && state.value == target;
}

static bool recover_old(const struct session *session, size_t index, enum efs_type type,
                        bool may_have_truncated)
{
    const struct ims_item *item = &ims_items[index];
    struct file_state state;
    bool ok = read_item(session, index, may_have_truncated, &state);
    log_state("rollback_check", index, &state);
    if (!ok || state.type != type)
        return false;
    if (state.read_ok && state.value == item->old_value)
        return true;
    if (state.read_ok && state.value != item->new_value)
        return false;
    // A regular file can be empty after our own O_TRUNC. Only a file whose
    // write was interrupted in this process may take that recovery path.
    bool acknowledged = write_item(session, index, type, item->old_value);
    bool restored = verify(session, index, type, item->old_value, "rollback_readback");
    return acknowledged && restored;
}

static int operate(const struct session *session)
{
    size_t count = session->mode == EFS_STATUS || session->with_opmode ? IMS_ITEMS : IMS_BASE_ITEMS;
    struct file_state before[IMS_ITEMS];
    bool preflight_ok = true;
    for (size_t i = 0; i < count; ++i) {
        const struct ims_item *item = &ims_items[i];
        bool ok = read_item(session, i, false, &before[i]);
        log_state(session->mode == EFS_STATUS ? "status" : "preflight", i, &before[i]);
        if (session->mode == EFS_APPLY && before[i].value != item->old_value)
            ok = false;
        if (session->mode == EFS_RESTORE && before[i].value != item->old_value &&
            before[i].value != item->new_value)
            ok = false;
        preflight_ok &= ok;
        if (!ok && session->mode != EFS_STATUS)
            break;
    }
    if (!preflight_ok || session->mode == EFS_STATUS)
        return preflight_ok ? 0 : OPERATION_FAILED;

    bool attempted[IMS_ITEMS] = {false};
    bool failed = false;
    size_t index = 0;
    for (size_t step = 0; step < count; ++step) {
        index = session->mode == EFS_APPLY ? step : count - 1 - step;
        const struct ims_item *item = &ims_items[index];
        uint8_t target = session->mode == EFS_APPLY ? item->new_value : item->old_value;
        if (!verify(session, index, before[index].type, before[index].value, "before_write")) {
            failed = true;
            break;
        }
        if (before[index].value == target)
            continue;
        attempted[index] = true;
        bool acknowledged = write_item(session, index, before[index].type, target);
        bool readback = verify(session, index, before[index].type, target, "write_readback");
        if (!acknowledged || !readback) {
            failed = true;
            break;
        }
    }
    if (!failed)
        return 0;

    bool restored = true;
    if (session->mode == EFS_APPLY) {
        for (size_t i = count; i-- > 0;) {
            if (attempted[i])
                restored &= recover_old(session, i, before[i].type, i == index);
        }
    } else if (attempted[index]) {
        restored = recover_old(session, index, before[index].type, true);
    }
    return restored ? OPERATION_FAILED : STATE_UNVERIFIED;
}

static bool parse_options(int argc, char **argv, struct session *session)
{
    if (argc < 2)
        return false;
    if (!strcmp(argv[1], "--status"))
        return argc == 2;
    if (!strcmp(argv[1], "--apply"))
        session->mode = EFS_APPLY;
    else if (!strcmp(argv[1], "--restore"))
        session->mode = EFS_RESTORE;
    else
        return false;

    bool approved = false;
    for (int i = 2; i < argc; ++i) {
        if (!session->with_opmode && !strcmp(argv[i], "--with-opmode")) {
            session->with_opmode = true;
        } else if (!approved && !strcmp(argv[i], "--i-have-owner-approval") && i + 1 < argc &&
                   !strcmp(argv[i + 1], "20261206-ims-minimal")) {
            approved = true;
            ++i;
        } else {
            return false;
        }
    }
    return approved;
}

static bool init_wait(void)
{
    pthread_condattr_t attr;
    if (pthread_condattr_init(&attr))
        return false;
    int rc = pthread_condattr_setclock(&attr, CLOCK_MONOTONIC);
    if (!rc)
        rc = pthread_cond_init(&reply.ready, &attr);
    pthread_condattr_destroy(&attr);
    return rc == 0;
}

static int lock_session(void)
{
    int fd = open(TALKMAN_LOCK_PATH, O_RDONLY | O_CREAT | O_NOFOLLOW | O_CLOEXEC | O_NONBLOCK,
                  0600);
    struct stat status;
    if (fd >= 0 && (fstat(fd, &status) || !S_ISREG(status.st_mode) ||
                    status.st_uid != geteuid() || status.st_nlink != 1 ||
                    flock(fd, LOCK_EX | LOCK_NB))) {
        close(fd);
        return -1;
    }
    return fd;
}

int main(int argc, char **argv)
{
    struct session session = {.client = -1, .mode = EFS_STATUS};
    setvbuf(stdout, NULL, _IOLBF, 0);
    if (!parse_options(argc, argv, &session)) {
        puts("{\"event\":\"arguments_rejected\","
             "\"usage\":\"talkman-efs-ims-set --status | (--apply|--restore) "
             "[--with-opmode] --i-have-owner-approval 20261206-ims-minimal\"}");
        return INVOCATION_FAILED;
    }
    if (session.mode != EFS_STATUS) {
        char value[PROP_VALUE_MAX];
        if (__system_property_get(write_property, value) != 1 || value[0] != '1') {
            puts("{\"event\":\"write_property_disabled\"}");
            return INVOCATION_FAILED;
        }
    }
    int lock = lock_session();
    if (lock < 0 || !init_wait()) {
        if (lock >= 0)
            close(lock);
        puts("{\"event\":\"session_setup_failed\"}");
        return INVOCATION_FAILED;
    }
    if (!Diag_LSM_Init(NULL)) {
        puts("{\"event\":\"diag_init_failed\"}");
        return OPERATION_FAILED;
    }
    uint16_t peripherals = 0;
    int rc = diag_get_dci_support_list(&peripherals);
    printf("{\"event\":\"dci_support\",\"rc\":%d,\"mask\":%u,\"subsystem\":19}\n",
           rc, (unsigned)peripherals);
    int result = OPERATION_FAILED;
    if (rc == DCI_SUCCESS && (peripherals & DCI_MPSS)) {
        uint16_t modem = DCI_MPSS;
        int signal_number = 0;
        rc = diag_register_dci_client(&session.client, &modem, 0, &signal_number);
        printf("{\"event\":\"dci_register\",\"rc\":%d}\n", rc);
        if (rc == DCI_SUCCESS && session.client >= 0) {
            result = operate(&session);
            rc = diag_release_dci_client(&session.client);
            if (rc != DCI_SUCCESS) {
                printf("{\"event\":\"dci_release_failed\",\"rc\":%d}\n", rc);
                if (!result)
                    result = OPERATION_FAILED;
            }
        }
    }
    if (!Diag_LSM_DeInit()) {
        puts("{\"event\":\"diag_deinit_failed\"}");
        if (!result)
            result = OPERATION_FAILED;
    }
    close(lock);
    printf("{\"event\":\"result\",\"code\":%d}\n", result);
    return result;
}
