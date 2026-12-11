// SPDX-License-Identifier: Apache-2.0
#define _POSIX_C_SOURCE 200809L
#include "efs_diag.h"
#include "efs_protocol.h"

#include <openssl/rand.h>
#include <pthread.h>
#include <stdio.h>
#include <string.h>
#include <time.h>

#ifndef TALKMAN_DIAG_STATUS
#define TALKMAN_DIAG_STATUS "/sys/kernel/debug/diag/status"
#endif

#ifndef TALKMAN_DIAG_TABLE
#define TALKMAN_DIAG_TABLE "/sys/kernel/debug/diag/table"
#endif

enum {
    DIAG_USB_MUX = 1, DIAG_MEMORY_MUX = 2, DIAG_CALLBACK_MODE = 6,
    HDLC_FLAG = 0x7e, HDLC_ESCAPE = 0x7d,
    // Covers four items, two methods per item, a full rollback and readback.
    MAX_REQUESTS = 192
};

extern bool Diag_LSM_Init(void *);
extern bool Diag_LSM_DeInit(void);
extern void diag_register_callback(int (*callback)(unsigned char *, int, void *), void *);
extern void diag_switch_logging(int, const char *);
extern int diag_callback_send_data(int processor, unsigned char *, int);

static struct {
    pthread_mutex_t lock;
    pthread_cond_t ready;
    bool started;
    bool waiting;
    bool spc_sent;
    bool spc_accepted;
    bool complete;
    bool discard;
    bool escaped;
    bool ambiguous[256];
    unsigned requests;
    uint16_t sequence;
    uint8_t request_prefix[16];
    size_t prefix_size;
    int rejection;
    uint8_t frame[RESPONSE_SIZE + 2];
    size_t frame_size;
    uint8_t response[RESPONSE_SIZE];
    size_t response_size;
} diag = {.lock = PTHREAD_MUTEX_INITIALIZER};

static bool diag_mode(int expected)
{
    FILE *status = fopen(TALKMAN_DIAG_STATUS, "r");
    if (!status)
        return false;

    const char *mode = expected == DIAG_USB_MUX ? "logging_mode: 1\n" : "logging_mode: 2\n";
    char line[256];
    bool mode_ok = false;
    bool usb_idle = false;
    while (fgets(line, sizeof(line), status)) {
        if (!strncmp(line, "logging_mode:", 13))
            mode_ok = !strcmp(line, mode);
        if (!strncmp(line, "usb_connected:", 14))
            usb_idle = !strcmp(line, "usb_connected: 0\n");
    }
    bool ok = !ferror(status) && mode_ok && usb_idle;
    fclose(status);
    return ok;
}

static bool unique_modem_routes(const uint8_t *spc)
{
    FILE *table = fopen(TALKMAN_DIAG_TABLE, "r");
    if (!table)
        return false;

    const unsigned ops[] = {DIAG_SPC_F, EFS_OPEN, EFS_CLOSE, EFS_READ, EFS_WRITE,
                            EFS_STAT, EFS_PUT};
    unsigned matches[sizeof(ops) / sizeof(ops[0])] = {0};
    char line[256];
    bool ok = fgets(line, sizeof(line), table) && !strncmp(line, "Client ids: Modem: 0,", 21);
    while (fgets(line, sizeof(line), table)) {
        unsigned cmd, subsystem, client, low, high;
        int pid;
        if (sscanf(line, "i: %*d, cmd_code: %x, subsys_id: %x, client: %u, "
                         "cmd_code_lo: %x, cmd_code_hi: %x, process_id: %d",
                   &cmd, &subsystem, &client, &low, &high, &pid) != 6 ||
            !strchr(line, '\n')) {
            ok = false;
            continue;
        }
        for (size_t i = 0; i < sizeof(ops) / sizeof(ops[0]); ++i) {
            unsigned opcode = i == 0 ? DIAG_SPC_F : 0x4b;
            unsigned selector = i == 0 ? spc[1] : 19;
            unsigned subcommand = i == 0 ? (unsigned)spc[2] | ((unsigned)spc[3] << 8) : ops[i];
            // Match diag_process_apps_pkt(), including the legacy wildcard.
            bool wildcard = cmd == 0xff && subsystem == 0xff;
            bool subsystem_match = subsystem == selector &&
                                   (cmd == opcode || (cmd == 0xff && opcode == 0x4b));
            unsigned key = wildcard ? opcode : subcommand;
            if ((wildcard || subsystem_match) && low <= key && key <= high) {
                ++matches[i];
                ok &= client == 0 && pid == -1;
            }
        }
    }
    ok &= !ferror(table);
    fclose(table);
    for (size_t i = 0; i < sizeof(ops) / sizeof(ops[0]); ++i)
        ok &= matches[i] == 1;
    return ok;
}

static bool crc_valid(const uint8_t *frame, size_t length)
{
    uint16_t crc = 0xffff;
    for (size_t i = 0; i < length; ++i) {
        crc ^= frame[i];
        for (unsigned bit = 0; bit < 8; ++bit)
            crc = (crc >> 1) ^ ((crc & 1) ? 0x8408 : 0);
    }
    // X.25 residue including the received low and high FCS bytes.
    return crc == 0xf0b8;
}

static void accept_frame(void)
{
    if (!diag.waiting || diag.complete || diag.discard || diag.escaped ||
        diag.frame_size < 3 ||
        !crc_valid(diag.frame, diag.frame_size))
        return;

    size_t size = diag.frame_size - 2;
    uint8_t first = diag.frame[0];
    bool spc = diag.request_prefix[0] == DIAG_SPC_F;
    bool security = first == DIAG_BAD_SPC_MODE_F || first == DIAG_BAD_SEC_MODE_F;
    bool error = security || (first >= 0x13 && first <= 0x15) || first == 0x18;
    bool echo = size == diag.prefix_size + 1 &&
                !memcmp(diag.frame + 1, diag.request_prefix, diag.prefix_size);
    if (error && (echo || (spc && security && size == 1))) {
        // Correlated DIAG errors echo the request. A bare security error
        // during SPC is also sufficient to fail closed.
        diag.rejection = first;
    } else {
        if (spc) {
            if (first != DIAG_SPC_F)
                return;
        } else {
            if (size < 4 || memcmp(diag.frame, diag.request_prefix, 4))
                return;
            if (diag.request_prefix[2] == EFS_PUT &&
                (size < 6 || memcmp(diag.frame + 4, diag.request_prefix + 12, 2)))
                return;
        }
        memcpy(diag.response, diag.frame, size);
        diag.response_size = size;
    }
    diag.complete = true;
    pthread_cond_signal(&diag.ready);
}

static int receive(unsigned char *bytes, int size, void *cookie)
{
    (void)cookie;
    pthread_mutex_lock(&diag.lock);
    for (int i = 0; bytes && i < size; ++i) {
        uint8_t byte = bytes[i];
        if (byte == HDLC_FLAG) {
            accept_frame();
            diag.frame_size = 0;
            diag.discard = false;
            diag.escaped = false;
            continue;
        }
        if (diag.discard)
            continue;
        if (!diag.escaped && byte == HDLC_ESCAPE) {
            diag.escaped = true;
            continue;
        }
        if (diag.frame_size == sizeof(diag.frame)) {
            diag.discard = true;
            continue;
        }
        diag.frame[diag.frame_size++] = diag.escaped ? byte ^ 0x20 : byte;
        diag.escaped = false;
    }
    pthread_mutex_unlock(&diag.lock);
    return 0;
}

const char *efs_diag_start(void)
{
    if (!diag_mode(DIAG_USB_MUX))
        return "diag_not_idle";

    pthread_condattr_t attr;
    if (pthread_condattr_init(&attr))
        return "diag_wait_setup_failed";
    int rc = pthread_condattr_setclock(&attr, CLOCK_MONOTONIC);
    if (!rc)
        rc = pthread_cond_init(&diag.ready, &attr);
    pthread_condattr_destroy(&attr);
    if (rc)
        return "diag_wait_setup_failed";
    if (RAND_bytes((uint8_t *)&diag.sequence, sizeof(diag.sequence)) != 1)
        return "diag_sequence_setup_failed";
    if (!Diag_LSM_Init(NULL))
        return "diag_init_failed";
    diag.started = true;

    if (!diag_mode(DIAG_USB_MUX))
        return "diag_not_idle";
    diag_register_callback(receive, NULL);
    diag_switch_logging(DIAG_CALLBACK_MODE, NULL);
    return diag_mode(DIAG_MEMORY_MUX) ? NULL : "diag_switch_failed";
}

bool efs_diag_stop(void)
{
    if (!diag.started)
        return true;
    // The local driver's release path restores the initial mux on close.
    bool stopped = Diag_LSM_DeInit();
    return diag_mode(DIAG_USB_MUX) && stopped;
}

bool efs_diag_can_exchange(unsigned op)
{
    return op < sizeof(diag.ambiguous) / sizeof(diag.ambiguous[0]) &&
           !diag.ambiguous[op];
}

const char *efs_diag_exchange(uint8_t *packet, size_t length,
                              uint8_t result[static RESPONSE_SIZE], size_t *size, int *code)
{
    *code = 0;
    *size = 0;
    bool spc = packet[0] == DIAG_SPC_F;
    unsigned op = spc ? DIAG_SPC_F : packet[2];
    if (spc && diag.spc_sent)
        return "spc_already_sent";
    if (spc && !unique_modem_routes(packet))
        return "diag_write_route_unverified";
    if (!spc && !diag.spc_accepted &&
        (op == EFS_PUT || op == EFS_WRITE ||
         (op == EFS_OPEN && (packet[4] || packet[5] || packet[6] || packet[7]))))
        return "spc_required";
    if (!efs_diag_can_exchange(op))
        return "ambiguous_reply_after_timeout";
    if (diag.requests >= MAX_REQUESTS)
        return "request_limit";
    if (!diag_mode(DIAG_MEMORY_MUX))
        return "diag_mode_changed";

    struct timespec deadline;
    if (clock_gettime(CLOCK_MONOTONIC, &deadline))
        return "diag_clock_failed";
    deadline.tv_sec += 3;
    ++diag.requests;

    pthread_mutex_lock(&diag.lock);
    if (op == EFS_PUT) {
        ++diag.sequence;
        packet[12] = (uint8_t)diag.sequence;
        packet[13] = (uint8_t)(diag.sequence >> 8);
    }
    diag.prefix_size = length < sizeof(diag.request_prefix) ? length : sizeof(diag.request_prefix);
    memcpy(diag.request_prefix, packet, diag.prefix_size);
    diag.rejection = 0;
    diag.complete = false;
    diag.waiting = true;
    pthread_mutex_unlock(&diag.lock);

    // Processor zero uses the local driver's registration table.
    if (spc)
        diag.spc_sent = true;
    int rc = diag_callback_send_data(0, packet, (int)length);
    pthread_mutex_lock(&diag.lock);
    const char *error = NULL;
    if (rc) {
        error = "diag_callback_send";
    } else {
        while (!diag.complete && !rc)
            rc = pthread_cond_timedwait(&diag.ready, &diag.lock, &deadline);
        if (!diag.complete) {
            error = "no_matching_reply";
        } else if (diag.rejection) {
            error = "diag_rejected";
            rc = diag.rejection;
        } else {
            *size = diag.response_size;
            memcpy(result, diag.response, *size);
            if (spc && *size == 2 && result[1] == 1)
                diag.spc_accepted = true;
        }
    }
    diag.waiting = false;
    pthread_mutex_unlock(&diag.lock);

    // Other operations have no nonce. A late reply must not satisfy the
    // next request of that operation, even if a descriptor gets reused.
    if (error && op != EFS_PUT && !diag.rejection)
        diag.ambiguous[op] = true;
    *code = rc;
    return error;
}
