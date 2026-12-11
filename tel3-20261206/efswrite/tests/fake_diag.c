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
    {"/nv/item_files/ims/IMS_enable", {0}, 1, 0100000, 0},
    {"/nv/item_files/modem/mmode/voice_domain_pref", {0}, 1, 0100000, 0},
    {"/nv/item_files/modem/mmode/sms_domain_pref", {0}, 1, 0160000, 0},
    {"/nv/item_files/ims/ims_operation_mode", {2}, 1, 0160000, 0},
};
static int opened = -1;
static bool writable, bad_readback_pending;
static unsigned writes;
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
    if (scenario("mismatch"))
        files[2].bytes[0] = 9;
    if (scenario("wide")) {
        files[2].length = 2;
        files[2].bytes[0] = 7;
    }
    if (scenario("missing"))
        files[2].length = -1;
    if (scenario("restore") || scenario("restore_short") || scenario("already")) {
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

bool Diag_LSM_DeInit(void)
{
    assert(opened == -1);
    fputs("bytes=", stderr);
    for (int i = 0; i < 4; ++i) {
        if (files[i].length > 0)
            fprintf(stderr, "%02x", (unsigned)files[i].bytes[0]);
        else
            fputs(files[i].length == 0 ? "__" : "--", stderr);
    }
    fprintf(stderr, " writes=%u\n", writes);
    return true;
}

int diag_get_dci_support_list(uint16_t *mask)
{
    *mask = 2;
    return 1001;
}

int diag_register_dci_client(int *id, uint16_t *mask, int proc, int *signal_number)
{
    assert(*mask == 2 && proc == 0 && *signal_number == 0);
    *id = 42;
    return 1001;
}

int diag_release_dci_client(int *id)
{
    assert(*id == 42);
    return 1001;
}

int diag_send_dci_async_req(int id, unsigned char *req, int length, unsigned char *resp,
                            int capacity, void (*callback)(unsigned char *, int, void *),
                            void *cookie)
{
    static unsigned char *late_response;
    static void *late_cookie;
    assert(id == 42 && capacity >= 32 && length >= 4);
    assert(req[0] == 0x4b && req[1] == 19 && req[3] == 0);
    if (late_response) {
        assert(late_response != resp);
        callback(late_response, 10, late_cookie);
        late_response = NULL;
    }
    memset(resp, 0, (size_t)capacity);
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
        }
        reply_length = 32;
        break;
    case 2:
        assert(opened == -1 && length > 12 && !get32(req + 8));
        index = file_index(req + 12, length - 12);
        assert(get32(req + 4) == 0 || get32(req + 4) == 0x201);
        writable = get32(req + 4) == 0x201;
        reply_length = 12;
        if (files[index].length < 0 ||
            (index == 1 && writable && scenario("open_fail")) ||
            (index == 1 && !writable && scenario("open_read_fail"))) {
            put32(resp + 4, UINT32_MAX);
            resp[8] = 13;
            break;
        }
        if (writable) {
            assert(files[index].type == 0100000);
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
        assert(req[12] == 0 || (opened == 0 && req[12] == 1) ||
               (opened == 1 && req[12] == 3));
        ++writes;
        ++files[opened].mutations;
        reply_length = 20;
        put32(resp + 4, handle);
        if (opened == 1 && (scenario("rollback_fail") ||
                            (files[opened].mutations == 1 &&
                             (scenario("short_write") || scenario("restore_short")))))
            break;
        if (opened == 1 && files[opened].mutations == 1 && scenario("bad_readback"))
            bad_readback_pending = true;
        resp[12] = 1;
        files[opened].bytes[0] = req[12];
        files[opened].length = 1;
        break;
    case 38:
        assert(opened == -1 && length > 15 && get32(req + 4) == 1 && !get32(req + 8));
        assert(req[12] == 0 && req[13] == 0);
        index = file_index(req + 15, length - 15);
        assert(files[index].type == 0160000 && files[index].length == 1);
        assert((index == 2 && (req[14] == 0 || req[14] == 1)) ||
               (index == 3 && (req[14] == 2 || req[14] == 5)));
        ++writes;
        ++files[index].mutations;
        reply_length = 10;
        if (index == 2 && files[index].mutations == 1 && scenario("put_errno")) {
            resp[6] = 5;
            break;
        }
        files[index].bytes[0] = req[14];
        if (index == 2 && files[index].mutations == 1 && scenario("lost_put_ack")) {
            late_response = resp;
            late_cookie = cookie;
            return 1001;
        }
        break;
    default:
        assert(!"Command outside the EFS allowlist");
    }
    callback(resp, reply_length, cookie);
    return 1001;
}
