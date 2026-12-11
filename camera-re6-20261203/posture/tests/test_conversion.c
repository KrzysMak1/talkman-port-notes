#define _GNU_SOURCE
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "af_posture.h"

static void check(const float input[3], const float expected[3])
{
    float xyz[3];
    assert(af_posture_convert(input, xyz));
    for (unsigned i = 0; i < 3; ++i)
        assert(fabsf(xyz[i] - expected[i]) < 1e-7f);
}

int main(int argc, char **argv)
{
    const float g = 9.80665f;
    const float axes[][3] = {{0, 0, -g}, {0, 0, g}, {0, g, 0}, {g, 0, 0},
                            {0, -g, 0}, {-g, 0, 0}, {0, g * 0.8660254f, -g / 2}};
    const float expected[][3] = {{0, 0, -1}, {0, 0, 1}, {0, 1, 0}, {1, 0, 0},
                                {0, -1, 0}, {-1, 0, 0}, {0, 0.8660254f, -0.5f}};
    const char *names[] = {"lens_up", "lens_down", "portrait", "landscape",
                           "inverted_portrait", "inverted_landscape", "tilted_up"};
    uint8_t settings[0x3ac];
    memset(settings, 0, sizeof(settings));
    for (unsigned i = 0; i < sizeof(axes) / sizeof(*axes); ++i) {
        float xyz[3];
        check(axes[i], expected[i]);
        assert(af_posture_convert(axes[i], xyz));
        af_posture_write_settings(settings, 1, xyz);
        assert(settings[0x358] == 1 && settings[0x357] == 0 && settings[0x368] == 0);
        assert(!memcmp(settings + 0x35c, xyz, sizeof(xyz)));
        assert(settings[0x110] == 0); /* 0x48D610 owns the destination. */
        if (argc == 2 && !strcmp(argv[1], "--vectors")) {
            printf("%s %a %a %a ", names[i], (double)xyz[0], (double)xyz[1], (double)xyz[2]);
            for (unsigned byte = 0x358; byte < 0x368; ++byte)
                printf("%02x", settings[byte]);
            putchar('\n');
        }
    }
    af_posture_write_settings(settings, 0, NULL);
    assert(settings[0x358] == 0 && settings[0x368] == 0);
    float xyz[3] = {23, 24, 25};
    const float rejected[][3] = {{NAN, 0, g}, {0, INFINITY, 0}, {0, 0, 0}, {0, 0, 2 * g}};
    for (unsigned i = 0; i < sizeof(rejected) / sizeof(*rejected); ++i) {
        assert(!af_posture_convert(rejected[i], xyz));
        assert(xyz[0] == 23 && xyz[1] == 24 && xyz[2] == 25);
    }
    assert(!af_posture_fresh(0, 100000));
    assert(!af_posture_fresh(100001, 100000));
    assert(af_posture_fresh(100000, 250000));
    assert(!af_posture_fresh(100000, 250001));
    assert(af_posture_mode("") == AF_POSTURE_OFF);
    assert(af_posture_mode("0") == AF_POSTURE_OFF);
    assert(af_posture_mode("10") == AF_POSTURE_OFF);
    assert(af_posture_mode("shadow") == AF_POSTURE_SHADOW);
    assert(af_posture_mode("1") == AF_POSTURE_APPLY);
    assert(!af_posture_lost(AF_POSTURE_APPLY, 0, 1000000));
    assert(!af_posture_lost(AF_POSTURE_APPLY, 100000, 350000));
    assert(af_posture_lost(AF_POSTURE_APPLY, 100000, 350001));
    assert(af_posture_lost(AF_POSTURE_APPLY, 100000, 99999));
    assert(af_posture_lost(AF_POSTURE_SHADOW, 100000, 100001));
    assert(af_posture_lost(AF_POSTURE_OFF, 100000, 100001));
    if (argc == 1)
        puts("PASS konwersja, swiezosc i wlacznik AF posture");
}
