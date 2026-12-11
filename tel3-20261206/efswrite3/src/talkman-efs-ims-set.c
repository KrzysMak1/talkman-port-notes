// SPDX-License-Identifier: Apache-2.0
#define _POSIX_C_SOURCE 200809L
#include <fcntl.h>
#include <openssl/sha.h>
#include <stdio.h>
#include <string.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <unistd.h>
#ifdef __ANDROID__
#include <sys/system_properties.h>
#else
// The host replay supplies this Bionic function with the other fake imports.
extern int __system_property_get(const char *, char *);
#define PROP_VALUE_MAX 92
#endif
#include "efs_diag.h"
#include "efs_protocol.h"

#ifndef TALKMAN_LOCK_PATH
#define TALKMAN_LOCK_PATH "/data/local/tmp/.talkman-efs-ims-set.lock"
#endif

enum { OPERATION_FAILED = 1, INVOCATION_FAILED = 2, STATE_UNVERIFIED = 3 };
static FILE *events;

static void log_line(const char *line)
{
    fprintf(events, "%s\n", line);
}

struct session {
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

static uint32_t get32(const uint8_t *in)
{
    return (uint32_t)in[0] | ((uint32_t)in[1] << 8) | ((uint32_t)in[2] << 16)
           | ((uint32_t)in[3] << 24);
}

static void protocol_error(struct efs_request request, const char *error, long code)
{
    fprintf(events, "{\"event\":\"protocol_error\",\"path\":\"%s\",\"op\":%u,"
           "\"error\":\"%s\",\"code\":%ld}\n",
           ims_items[request.item].path, request.op, error, code);
}

static bool exchange(const struct session *session, struct efs_request request,
                     uint8_t result[static RESPONSE_SIZE], size_t *size)
{
    uint8_t packet[256];
    size_t length = efs_request(packet, session->mode, session->with_opmode, request);
    if (!length)
        return false;
    int code;
    const char *error = efs_diag_exchange(packet, length, result, size, &code);
    if (error) {
        protocol_error(request, error, code);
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

static bool open_item(const struct session *session, struct efs_request request, uint32_t *fd)
{
    request.op = EFS_OPEN;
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
        (state->size != 1 && !(allow_empty && !state->size)))
        return false;

    uint32_t fd;
    if (!open_item(session, request, &fd))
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
    fprintf(events, "{\"event\":\"%s\",\"path\":\"%s\",\"old\":\"%02x\",\"new\":\"%02x\",",
           event, item->path, (unsigned)item->old_value, (unsigned)item->new_value);
    if (state->stat_ok) {
        fprintf(events, "\"type\":\"%06o\",\"bytes\":%u,", (unsigned)state->type,
               (unsigned)state->size);
    } else {
        fputs("\"type\":null,\"bytes\":null,", events);
    }
    if (!state->read_ok) {
        log_line("\"readback\":null,\"sha256\":null}");
        return;
    }
    uint8_t digest[SHA256_DIGEST_LENGTH];
    SHA256(&state->value, 1, digest);
    fprintf(events, "\"readback\":\"%02x\",\"sha256\":\"", (unsigned)state->value);
    for (size_t i = 0; i < sizeof(digest); ++i)
        fprintf(events, "%02x", (unsigned)digest[i]);
    log_line("\"}");
}

enum write_method { METHOD_NONE, METHOD_PUT, METHOD_OPEN };
enum write_outcome { WRITE_FAILED, WRITE_UNCHANGED, WRITE_VERIFIED, WRITE_UNACKNOWLEDGED };

struct attempt {
    enum write_method method;
    unsigned methods;
    bool may_have_truncated;
};

static const char *method_name(enum write_method method)
{
    return method == METHOD_PUT ? "put" : "open_write_close";
}

static bool authenticate(const struct session *session)
{
    uint8_t packet[256], result[RESPONSE_SIZE];
    const struct efs_request request = {.op = DIAG_SPC_F};
    size_t length = efs_request(packet, session->mode, session->with_opmode, request);
    size_t size;
    int code;
    if (!length)
        return false;

    const char *error = efs_diag_exchange(packet, length, result, &size, &code);
    const char *outcome = "malformed";
    char reply[7] = "null";
    if (error) {
        if (!strcmp(error, "diag_rejected")) {
            bool locked = code == DIAG_BAD_SPC_MODE_F || code == DIAG_BAD_SEC_MODE_F;
            outcome = locked ? "locked" : "rejected";
            snprintf(reply, sizeof(reply), "\"%02x\"", (unsigned)code & 0xff);
        } else {
            outcome = !strcmp(error, "no_matching_reply") ? "unanswered" : "transport_error";
        }
    } else if (size == 2) {
        snprintf(reply, sizeof(reply), "\"41%02x\"", (unsigned)result[1]);
        if (result[1] == 0)
            outcome = "rejected";
        if (result[1] == 1)
            outcome = "accepted";
    }
    fprintf(events, "{\"event\":\"spc\",\"op\":65,\"outcome\":\"%s\","
            "\"reply\":%s,\"bytes\":%zu,\"transport\":\"%s\",\"code\":%d}\n",
            outcome, reply, size, error ? error : "ok", code);
    return !error && size == 2 && result[1] == 1;
}

static bool write_command(const struct session *session, struct efs_request request,
                          enum write_method method, bool *closed,
                          struct attempt *attempt)
{
    uint8_t result[RESPONSE_SIZE];
    size_t size;
    if (method == METHOD_PUT) {
        request.op = EFS_PUT;
        return exchange(session, request, result, &size) &&
               check_reply(request, result, size, 10, 6);
    }

    // Avoid truncating if the session can no longer match WRITE or CLOSE.
    if (!efs_diag_can_exchange(EFS_OPEN) || !efs_diag_can_exchange(EFS_WRITE) ||
        !efs_diag_can_exchange(EFS_CLOSE)) {
        request.op = EFS_OPEN;
        protocol_error(request, "open_write_close_unavailable", 0);
        return false;
    }
    uint32_t fd;
    attempt->may_have_truncated = true;
    if (!open_item(session, request, &fd))
        return false;
    struct efs_write_handle handle = {.item = request.item, .fd = fd, .value = *request.payload};
    request.op = EFS_WRITE;
    request.fd = fd;
    request.write_handle = &handle;
    bool ok = exchange(session, request, result, &size) &&
              check_reply(request, result, size, 20, 16);
    if (ok && (get32(result + 4) != fd || get32(result + 8) != 0 ||
               get32(result + 12) != 1)) {
        protocol_error(request, "write_reply_fields", 0);
        ok = false;
    }
    *closed = close_item(session, request.item, fd);
    return ok && *closed;
}

static enum write_outcome try_method(const struct session *session, size_t index,
                                     const struct file_state *before, uint8_t target,
                                     enum write_method method, bool rollback,
                                     struct attempt *attempt)
{
    struct efs_request request = {
        .item = index, .type = before->type, .payload = &target, .size = 1,
    };
    attempt->method = method;
    attempt->methods |= 1u << method;
    fprintf(events, "{\"event\":\"write_start\",\"path\":\"%s\",\"method\":\"%s\","
            "\"phase\":\"%s\",\"bytes\":1,\"target\":\"%02x\"}\n",
            ims_items[index].path, method_name(method), rollback ? "rollback" : "forward",
            (unsigned)target);
    bool closed = true;
    bool ack = write_command(session, request, method, &closed, attempt);
    struct file_state state;
    bool read_ok = read_item(session, index, true, &state);
    log_state(rollback ? "rollback_readback" : "write_readback", index, &state);

    enum write_outcome outcome = WRITE_FAILED;
    const char *name = "failed";
    if (closed && read_ok && state.type == before->type) {
        if (state.read_ok && state.value == target) {
            outcome = ack ? WRITE_VERIFIED : WRITE_UNACKNOWLEDGED;
            name = ack ? "verified" : "target_without_ack";
        } else if (state.size == before->size && (!state.size || state.value == before->value)) {
            outcome = WRITE_UNCHANGED;
            name = "unchanged";
        }
    }
    fprintf(events, "{\"event\":\"write_method\",\"path\":\"%s\",\"method\":\"%s\","
            "\"phase\":\"%s\",\"ack\":%s,\"outcome\":\"%s\"}\n",
            ims_items[index].path, method_name(method), rollback ? "rollback" : "forward",
            ack ? "true" : "false", name);
    return outcome;
}

static enum write_outcome write_item(const struct session *session, size_t index,
                                     const struct file_state *before, uint8_t target,
                                     enum write_method first, bool rollback,
                                     struct attempt *attempt)
{
    if (before->type == EFS_REGULAR)
        first = METHOD_OPEN;
    enum write_outcome outcome = try_method(session, index, before, target, first, rollback,
                                            attempt);
    if (outcome != WRITE_UNCHANGED || before->type != EFS_ITEM)
        return outcome;
    enum write_method other = first == METHOD_PUT ? METHOD_OPEN : METHOD_PUT;
    return try_method(session, index, before, target, other, rollback, attempt);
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
                        struct attempt attempt)
{
    const struct ims_item *item = &ims_items[index];
    struct file_state state;
    bool ok = read_item(session, index, attempt.may_have_truncated, &state);
    log_state("rollback_check", index, &state);
    if (!ok || state.type != type)
        return false;
    if (state.read_ok && state.value == item->old_value)
        return true;
    if (state.read_ok && state.value != item->new_value)
        return false;
    // Empty recovery is allowed only after a potentially truncating OPEN
    // issued by this process, for this already-allowlisted item.
    enum write_outcome outcome = write_item(session, index, &state, item->old_value,
                                           attempt.method, true, &attempt);
    return outcome == WRITE_VERIFIED || outcome == WRITE_UNACKNOWLEDGED;
}

static int operate(const struct session *session)
{
    size_t count = session->mode == EFS_STATUS || session->with_opmode ? IMS_ITEMS : IMS_BASE_ITEMS;
    struct file_state before[IMS_ITEMS];
    bool preflight_ok = true;
    bool needs_write = false;
    for (size_t i = 0; i < count; ++i) {
        const struct ims_item *item = &ims_items[i];
        bool ok = read_item(session, i, false, &before[i]);
        log_state(session->mode == EFS_STATUS ? "status" : "preflight", i, &before[i]);
        if (session->mode == EFS_APPLY)
            ok = ok && before[i].value == item->old_value;
        if (session->mode == EFS_RESTORE)
            ok = ok && (before[i].value == item->old_value || before[i].value == item->new_value);
        needs_write |= before[i].value != item->old_value;
        preflight_ok &= ok;
        if (!ok && session->mode != EFS_STATUS)
            break;
    }
    if (!preflight_ok || session->mode == EFS_STATUS)
        return preflight_ok ? 0 : OPERATION_FAILED;
    if (session->mode == EFS_RESTORE && !needs_write)
        return 0;
    if (!authenticate(session))
        return OPERATION_FAILED;

    struct attempt attempts[IMS_ITEMS] = {0};
    unsigned probed = 0;
    enum write_method preferred = METHOD_PUT;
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

        // Once the first method works, test the other on the next item.
        enum write_method first = preferred;
        if ((probed & (1u << METHOD_PUT)) == 0)
            first = METHOD_PUT;
        else if ((probed & (1u << METHOD_OPEN)) == 0)
            first = METHOD_OPEN;
        enum write_outcome outcome = write_item(session, index, &before[index], target, first,
                                                false, &attempts[index]);
        if (outcome != WRITE_VERIFIED) {
            failed = true;
            break;
        }
        probed |= attempts[index].methods;
        preferred = attempts[index].method;
    }
    if (!failed) {
        for (size_t i = 0; i < count; ++i) {
            uint8_t target = session->mode == EFS_APPLY ? ims_items[i].new_value
                                                        : ims_items[i].old_value;
            failed |= !verify(session, i, before[i].type, target, "final_readback");
        }
    }
    if (!failed)
        return 0;

    bool restored = true;
    for (size_t i = count; i-- > 0;) {
        if (attempts[i].method != METHOD_NONE)
            restored &= recover_old(session, i, before[i].type, attempts[i]);
    }
    // A restore may have stopped before visiting some of the NEW items.
    if (session->mode == EFS_RESTORE) {
        for (size_t i = 0; i < count; ++i)
            restored &= verify(session, i, before[i].type, ims_items[i].old_value,
                               "rollback_final_readback");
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
    struct session session = {.mode = EFS_STATUS};
    // libdiag can print to stdout. Keep those diagnostics off the JSON stream.
    int log_fd = fcntl(STDOUT_FILENO, F_DUPFD_CLOEXEC, 3);
    if (log_fd < 0)
        return INVOCATION_FAILED;
    events = fdopen(log_fd, "w");
    if (!events) {
        close(log_fd);
        return INVOCATION_FAILED;
    }
    if (dup2(STDERR_FILENO, STDOUT_FILENO) < 0)
        return INVOCATION_FAILED;
    setvbuf(events, NULL, _IOLBF, 0);
    if (!parse_options(argc, argv, &session)) {
        log_line("{\"event\":\"arguments_rejected\","
             "\"usage\":\"talkman-efs-ims-set-v4 --status | (--apply|--restore) "
             "[--with-opmode] --i-have-owner-approval 20261206-ims-minimal\"}");
        return INVOCATION_FAILED;
    }
    if (session.mode != EFS_STATUS) {
        char value[PROP_VALUE_MAX];
        if (__system_property_get(write_property, value) != 1 || value[0] != '1') {
            log_line("{\"event\":\"write_property_disabled\"}");
            return INVOCATION_FAILED;
        }
    }
    int lock = lock_session();
    if (lock < 0) {
        log_line("{\"event\":\"session_setup_failed\"}");
        return INVOCATION_FAILED;
    }
    const char *error = efs_diag_start();
    int result = INVOCATION_FAILED;
    if (error) {
        fprintf(events, "{\"event\":\"%s\"}\n", error);
    } else {
        log_line("{\"event\":\"diag_callback_ready\",\"subsystem\":19}");
        result = operate(&session);
    }
    if (!efs_diag_stop()) {
        log_line("{\"event\":\"diag_cleanup_unverified\"}");
        if (result != STATE_UNVERIFIED)
            result = OPERATION_FAILED;
    }
    close(lock);
    fprintf(events, "{\"event\":\"result\",\"code\":%d}\n", result);
    return result;
}
