#define _GNU_SOURCE
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "color_calibration_file.h"
#include "talkman_dng_profile.h"

static void check_file(const char *path, size_t size, uint32_t hash, bool expected)
{
    assert(color_calibration_matches(path, size, hash) == expected);
    assert(talkman_dng_file_fingerprint(path, size, hash) == expected);
}

int main(int argc, char **argv)
{
    assert(argc == 2);
    char path[4096], link[4096];
    assert(snprintf(path, sizeof(path), "%s/identity.bin", argv[1]) > 0);
    assert(snprintf(link, sizeof(link), "%s/link.bin", argv[1]) > 0);
    check_file(path, 5, 0x4f9f2cabu, false);
    FILE *file = fopen(path, "wb");
    assert(file && fwrite("hello", 1, 5, file) == 5 && fclose(file) == 0);
    check_file(path, 5, 0x4f9f2cabu, true);
    check_file(path, 4, 0x4f9f2cabu, false);
    check_file(path, 6, 0x4f9f2cabu, false);
    check_file(path, 5, 0x4f9f2caau, false);
    assert(symlink(path, link) == 0);
    check_file(link, 5, 0x4f9f2cabu, false);
    check_file(argv[1], 5, 0x4f9f2cabu, false);
    struct talkman_dng_profile profile;
    assert(!talkman_load_owner_dng_profile(0, 0, path, path, &profile));
    assert(!talkman_load_owner_dng_profile(1, 1, path, path, &profile));
    assert(!talkman_load_owner_dng_profile(0, 1, path, path, &profile));
    uint8_t wire[TALKMAN_DNG_PROFILE_WIRE_SIZE];
    talkman_dng_encode_profile(&talkman_owner_dng_profile, wire);
    assert(!memcmp(wire, "LDP1", 4));
    assert(unlink(path) == 0);
    assert(mkfifo(path, 0600) == 0);
    check_file(path, 5, 0x4f9f2cabu, false);
    puts("PASS kalibracja CCM/DNG: zgodna, brak, rozmiar, inny FNV, symlink, katalog i FIFO");
}
