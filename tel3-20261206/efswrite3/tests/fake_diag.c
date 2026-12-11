// SPDX-License-Identifier: Apache-2.0
#include <assert.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static struct {
    const char *path;
    uint8_t bytes[2];
    int length;
    unsigned type;
    unsigned mutations;
} files[] = {
    {"/nv/item_files/ims/IMS_enable", {0}, 1, 0160000, 0},
    {"/nv/item_files/modem/mmode/voice_domain_pref", {0}, 1, 0160000, 0},
    {"/nv/item_files/modem/mmode/sms_domain_pref", {0}, 1, 0160000, 0},
    {"/nv/item_files/ims/ims_operation_mode", {2}, 1, 0160000, 0},
};
static int opened = -1;
static bool writable, bad_readback_pending;
static unsigned spc, puts_sent, opens_for_write, writes;
static bool callback_mode;
static int (*receive)(unsigned char *, int, void *);
static void *receive_cookie;
static const unsigned handle = 2;

static bool scenario(const char *name)
{
    const char *value = getenv("EFS_TEST_SCENARIO");
    return value && !strcmp(value, name);
}

static uint32_t get32(const uint8_t *in)
{
    return (uint32_t)in[0] | ((uint32_t)in[1] << 8) | ((uint32_t)in[2] << 16)
           | ((uint32_t)in[3] << 24);
}

static void put32(uint8_t *out, uint32_t value)
{
    for (unsigned i = 0; i < 4; ++i)
        out[i] = (uint8_t)(value >> (i * 8));
}

static int file_index(const uint8_t *path, int length)
{
    for (int i = 0; i < 4; ++i) {
        size_t expected = strlen(files[i].path) + 1;
        if (length == (int)expected && !memcmp(files[i].path, path, expected))
            return i;
    }
    assert(!"Path outside the four fixtures");
    return -1;
}

int __system_property_get(const char *name, char *value)
{
    assert(!strcmp(name, "debug.talkman.efs_ims_write"));
    const char *enabled = getenv("EFS_TEST_ENABLE");
    assert(enabled && strlen(enabled) == 1);
    strcpy(value, enabled);
    return 1;
}

bool Diag_LSM_Init(void *unused)
{
    assert(!unused && !scenario("no_diag"));
    if (scenario("regular"))
        files[0].type = 0100000;
    if (scenario("mismatch"))
        files[2].bytes[0] = 9;
    if (scenario("wide")) {
        files[2].length = 2;
        files[2].bytes[0] = 7;
    }
    if (scenario("missing"))
        files[2].length = -1;
    if (scenario("restore") || scenario("already")) {
        files[0].bytes[0] = 1;
        files[1].bytes[0] = 3;
        files[2].bytes[0] = 1;
    }
    if (scenario("restore")) {
        files[1].bytes[0] = 0;
        files[3].bytes[0] = 5;
    }
    return true;
}

static void set_mode(int mode)
{
    FILE *status = fopen(TALKMAN_DIAG_STATUS, "w");
    assert(status);
    assert(fprintf(status, "logging_mode: %d\nusb_connected: 0\n", mode) > 0);
    assert(fclose(status) == 0);
}

bool Diag_LSM_DeInit(void)
{
    assert(opened == -1);
    set_mode(1);
    fputs("bytes=", stderr);
    for (int i = 0; i < 4; ++i) {
        if (files[i].length > 0)
            fprintf(stderr, "%02x", (unsigned)files[i].bytes[0]);
        else
            fputs(files[i].length == 0 ? "__" : "--", stderr);
    }
    fprintf(stderr, " spc=%u put=%u open=%u write=%u\n",
            spc, puts_sent, opens_for_write, writes);
    return true;
}

void diag_register_callback(int (*callback)(unsigned char *, int, void *), void *cookie)
{
    assert(callback && !receive);
    receive = callback;
    receive_cookie = cookie;
}

void diag_switch_logging(int mode, const char *path)
{
    assert(mode == 6 && !path && receive && !callback_mode);
    callback_mode = true;
    if (!scenario("switch_failed"))
        set_mode(2);
}

static void emit(const uint8_t *response, size_t length, bool corrupt)
{
    uint8_t bytes[64], framed[129];
    assert(length <= sizeof(bytes) - 2);
    memcpy(bytes, response, length);
    uint16_t crc = 0xffff;
    for (size_t i = 0; i < length; ++i) {
        crc ^= bytes[i];
        for (int bit = 0; bit < 8; ++bit)
            crc = (crc & 1) ? (crc >> 1) ^ 0x8408 : crc >> 1;
    }
    crc ^= 0xffff;
    bytes[length++] = (uint8_t)crc ^ (uint8_t)corrupt;
    bytes[length++] = (uint8_t)(crc >> 8);
    int end = 0, split = 2;
    for (size_t i = 0; i < length; ++i) {
        if (bytes[i] == 0x7d || bytes[i] == 0x7e) {
            framed[end++] = 0x7d;
            split = end;  // split directly after the escape byte
            framed[end++] = bytes[i] ^ 0x20;
        } else {
            framed[end++] = bytes[i];
        }
    }
    framed[end++] = 0x7e;
    assert(receive(framed, split, receive_cookie) == 0);
    assert(receive(framed + split, end - split, receive_cookie) == 0);
}

int diag_callback_send_data(int processor, unsigned char *req, int length)
{
    static bool late_pending;
    static uint8_t late_response[10];
    uint8_t resp[64] = {0};
    assert(callback_mode && processor == 0 && length >= 4);
    if (req[0] == 0x41) {
        assert(length == 7 && !memcmp(req, "A000000", 7) && !spc++);
        if (scenario("spc_silent"))
            return 0;
        if (scenario("spc_lockout") || scenario("spc_security")) {
            resp[0] = scenario("spc_lockout") ? 0x42 : 0x47;
            memcpy(resp + 1, req, (size_t)length);
            emit(resp, (size_t)length + 1, false);
            return 0;
        }
        resp[0] = 0x41;
        resp[1] = scenario("spc_rejected") ? 0 : 1;
        emit(resp, 2, true);
        emit(resp, scenario("spc_malformed") ? 3 : 2, false);
        return 0;
    }
    assert(req[0] == 0x4b && req[1] == 19 && req[3] == 0);
    memcpy(resp, req, 4);
    int reply_length = 0;
    int index;
    switch (req[2]) {
    case 15:
        assert(opened == -1);
        index = file_index(req + 4, length - 4);
        if (files[index].length < 0) {
            resp[4] = 2;
        } else {
            put32(resp + 8, files[index].type | 0600);
            put32(resp + 12, (uint32_t)files[index].length);
            resp[31] = 0x7e;  // forces HDLC escaping in a valid reply
        }
        reply_length = 32;
        break;
    case 2:
        assert(opened == -1 && length > 12 && !get32(req + 8));
        index = file_index(req + 12, length - 12);
        assert(get32(req + 4) == 0 || get32(req + 4) == 0x201);
        writable = get32(req + 4) == 0x201;
        if (writable) {
            assert(spc == 1);
            ++opens_for_write;
            if (scenario("open_silent"))
                return 0;
        }
        reply_length = 12;
        if (files[index].length < 0 ||
            (writable && scenario("no_methods")) ||
            (index == 1 && !writable && scenario("open_read_fail"))) {
            put32(resp + 4, UINT32_MAX);
            resp[8] = 13;
            break;
        }
        if (writable) {
            files[index].length = 0;
        }
        opened = index;
        put32(resp + 4, handle);
        break;
    case 3:
        assert(length == 8 && opened >= 0 && get32(req + 4) == handle);
        if (opened == 1 && writable && files[opened].mutations == 1 && scenario("close_fail"))
            resp[4] = 5;
        opened = -1;
        reply_length = 8;
        break;
    case 4:
        assert(length == 16 && opened >= 0 && !writable && get32(req + 4) == handle);
        assert(get32(req + 8) == 2 && get32(req + 12) == 0);
        put32(resp + 4, handle);
        reply_length = 20;
        if (opened == 1 && scenario("read_fail")) {
            resp[16] = 5;
            break;
        }
        put32(resp + 12, (uint32_t)files[opened].length);
        memcpy(resp + 20, files[opened].bytes, (size_t)files[opened].length);
        reply_length += files[opened].length;
        if (opened == 1 && bad_readback_pending) {
            resp[20] = 0xff;
            bad_readback_pending = false;
        }
        break;
    case 5:
        assert(length == 13 && opened >= 0 && writable && get32(req + 4) == handle);
        assert(get32(req + 8) == 0);
        const uint8_t old[] = {0, 0, 0, 2}, new[] = {1, 3, 1, 5};
        assert(spc == 1 && (req[12] == old[opened] || req[12] == new[opened]));
        ++writes;
        ++files[opened].mutations;
        reply_length = 20;
        put32(resp + 4, handle);
        if (opened == 1 && (scenario("rollback_fail") ||
                            (files[opened].mutations == 1 && scenario("short_write"))))
            break;
        if (opened == 1 && scenario("write_silent"))
            return 0;
        if (opened == 1 && files[opened].mutations == 1 && scenario("bad_readback"))
            bad_readback_pending = true;
        resp[12] = 1;
        files[opened].bytes[0] = req[12];
        files[opened].length = 1;
        break;
    case 38: {
        assert(opened == -1 && length > 15 && get32(req + 4) == 1 && !get32(req + 8));
        resp[4] = req[12];
        resp[5] = req[13];
        if (late_pending) {
            assert(resp[4] != late_response[4] || resp[5] != late_response[5]);
            emit(late_response, sizeof(late_response), false);
            late_pending = false;
        }
        index = file_index(req + 15, length - 15);
        assert(spc == 1 && files[index].type == 0160000);
        ++puts_sent;
        if (scenario("put_silent") || scenario("no_methods") || scenario("open_silent"))
            return 0;
        const uint8_t old[] = {0, 0, 0, 2}, new[] = {1, 3, 1, 5};
        assert(req[14] == old[index] || req[14] == new[index]);
        ++files[index].mutations;
        reply_length = 10;
        if (files[index].mutations == 1 && scenario("item_refused")) {
            uint8_t rejected[17] = {0x13};
            memcpy(rejected + 1, req, sizeof(rejected) - 1);
            emit(rejected, sizeof(rejected), false);
            return 0;
        }
        if (index == 1 && scenario("rollback_fail")) {
            resp[6] = 5;
            break;
        }
        files[index].bytes[0] = req[14];
        files[index].length = 1;
        if (files[index].mutations == 1 && index == 0 && scenario("lost_put_ack")) {
            memcpy(late_response, resp, sizeof(late_response));
            late_response[6] = 5;  // stale failure must not poison the rollback
            late_pending = true;
            return 0;
        }
        break;
    }
    default:
        assert(!"Command outside the EFS allowlist");
    }
    uint8_t wrong[64];
    memcpy(wrong, resp, sizeof(wrong));
    wrong[1] = 62;
    emit(wrong, (size_t)reply_length, false);
    emit(resp, (size_t)reply_length, true);
    emit(resp, (size_t)reply_length, false);
    return 0;
}
