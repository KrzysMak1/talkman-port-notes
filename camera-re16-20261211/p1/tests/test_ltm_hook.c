#include <assert.h>
#include <stdarg.h>
#include <stdio.h>

#include "windows_ltm_hook.c"

static const char *re16_value = "";
static int ltm_on = 1;
static int expected_mode;

int __system_property_get(const char *key, char *value)
{
    const char *setting = strcmp(key, "persist.vendor.camera.talkman.re16.ltm") == 0 ?
        re16_value : ltm_on ? "1" : "0";
    strcpy(value, setting);
    return strlen(setting);
}

int __android_log_print(int priority, const char *tag, const char *fmt, ...)
{
    (void)priority;
    (void)tag;
    (void)fmt;
    return 0;
}

int talkman_tone_sample(unsigned profile, uint32_t session, const struct tone_aec *aec,
                        uint64_t now, struct windows_tone_sample *out)
{
    (void)profile;
    (void)session;
    (void)aec;
    (void)now;
    (void)out;
    return 0;
}

/* The donor holds 32-bit pointers; -no-pie keeps these static arrays below 4 GiB. */
static uint8_t context[0x1c + 4];
static uint8_t state[0x3300];
static uint8_t native[sizeof(state)];
static uint8_t chromatix[0xe7c4];
static uint32_t packed_mc[64], packed_ss[64];

static int writer(void *ctx, void *private)
{
    assert(ctx == context && private == state);
    if (expected_mode < 0) {
        assert(memcmp(state + 0x50, native + 0x50, sizeof(state) - 0x50) == 0);
        return 1;
    }
    unsigned sc_offset = expected_mode ? 0x350 : 0x250;
    unsigned ss_offset = expected_mode ? 0x250 : 0x350;
    assert(memcmp(state + sc_offset, windows_ltm_sc, sizeof(windows_ltm_sc)) == 0);
    assert(memcmp(state + ss_offset, packed_ss, sizeof(packed_ss)) == 0);
    assert(memcmp(state + 0x50, packed_mc, sizeof(packed_mc)) == 0);
    assert(memcmp(state + 0x150, native + 0x150, 0x100) == 0);
    assert(memcmp(state + 0x450, native + 0x450, sizeof(state) - 0x450) == 0);
    assert(!tone_word(state, 0x48) && !tone_word(state, 0x4c));
    return 1;
}

static void write_word(void *ptr, unsigned off, uint32_t value)
{
    memcpy((uint8_t *)ptr + off, &value, sizeof(value));
}

static void run_writer(const char *property, int expected)
{
    re16_value = property;
    expected_mode = expected;
    assert(talkman_ltm_dmi(context, state, writer));
    assert(memcmp(state, native, sizeof(state)) == 0);
}

int main(void)
{
    /* Four trailing bytes adjust the fingerprint of the preceding zero bytes. */
    unsigned fingerprint_offset = 0x4184 - 4;
    memcpy(chromatix + fingerprint_offset, "\xe8\xe1\xed\x97", 4);
    write_word(chromatix, 0xe49c, 1);
    write_word(chromatix, 0xe7b0, 256);
    write_word(chromatix, 0xe4d4, 320);
    write_word(context, 0x1c, (uintptr_t)chromatix);
    memset(state, 0x35, sizeof(state));
    write_word(state, 0x32f8, 0);
    memcpy(native, state, sizeof(state));
    assert(rear_profile(context, state) == chromatix);
    slots[0] = (struct ltm_frame){.context = context, .chromatix = chromatix,
        .time_us = now_us(), .strength = .75f};
    windows_ltm_pack(packed_mc, windows_ltm_mc, slots[0].strength);
    windows_ltm_pack(packed_ss, windows_ltm_ss, slots[0].strength);
    run_writer("", 0);
    run_writer("0", 0);
    run_writer("invalid", 0);
    run_writer("1", -1);
    slots[0].re16 = 1;
    run_writer("1", 1);
    ltm_on = 0;
    run_writer("1", -1);
    assert(!slots[0].restore);
    puts("PASS: LTM default OFF, selected SC/SS banks and native restore");
    return 0;
}
