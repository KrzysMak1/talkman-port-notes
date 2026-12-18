#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void pool_free(void *p) { free(p); }

static uintptr_t dispatch(unsigned va, uintptr_t a, uintptr_t b, uintptr_t c,
                          uintptr_t d, uintptr_t e);

#define f1(a) (a), 0, 0, 0, 0
#define f3(a,b,c) (a), (b), (c), 0, 0
#define f4(a,b,c,d) (a), (b), (c), (d), 0
#define f5(a,b,c,d,e) (a), (b), (c), (d), (e)
#define FN(signature,va) FN_##signature##_##va
#define FN_f1_0x48bab8(a) dispatch(0x48bab8, f1(a))
#define FN_f1_0x48c71c(a) dispatch(0x48c71c, f1(a))
#define FN_f3_0x48bb54(a,b,c) dispatch(0x48bb54, f3(a,b,c))
#define FN_f3_0x48f41c(a,b,c) dispatch(0x48f41c, f3(a,b,c))
#define FN_f4_0x4810f0(a,b,c,d) dispatch(0x4810f0, f4(a,b,c,d))
#define FN_f5_0x48bba8(a,b,c,d,e) dispatch(0x48bba8, f5(a,b,c,d,e))
#include "original_gamma_engine.h"

static unsigned expected_flag, calls;
static float expected_ev;

static uintptr_t dispatch(unsigned va, uintptr_t a, uintptr_t b, uintptr_t c,
                          uintptr_t d, uintptr_t e)
{
    if (va == 0x48bba8) {
        float ev;
        memcpy(&ev, (const uint8_t *)c + 0x10, sizeof(ev));
        assert(ev == expected_ev);
        assert(((const uint8_t *)d)[0x0c] == expected_flag);
        assert(((const uint32_t *)b)[1] == 256 && *(const uint32_t *)e == 0);
        assert(a == 1);
        ++calls;
    }
    return 0;
}

int main(void)
{
    uint8_t settings[0x3ac] = {0}, descriptor[0x30] = {0};
    uint8_t table[256] = {0}, result[0xc10] = {0}, context[0xb8] = {0};
    uint8_t block[0xc00] = {0}, curve[256];
    uint16_t rgb[768];
    struct original_gamma_engine engine = {1, settings, descriptor, table, result, context, block};
    struct original_gamma_input input = {256, 256, 0, 0, 0};
    assert(!original_gamma_frame(&engine, &input, curve, rgb));
    expected_flag = 1;
    expected_ev = input.exposure_adjustment = 1.5f;
    assert(!original_gamma_frame_with_descriptor(&engine, &input, 1, curve, rgb));
    expected_flag = 0;
    assert(!original_gamma_frame(&engine, &input, curve, rgb));
    original_gamma_destroy(NULL);
    assert(original_gamma_construct(NULL, 0) == 1);
    assert(calls == 3);
    puts("PASS gamma: explicit EV and descriptor byte, legacy zero and per-frame reset");
}
