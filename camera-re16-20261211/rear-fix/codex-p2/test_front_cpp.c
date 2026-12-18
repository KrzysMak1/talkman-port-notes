#include <assert.h>
#include <stdio.h>
#include <stdlib.h>

#include "talkman_cpp_chromatix.c"

unsigned char talkman_cpp_chromatix_data[0x884c];
static unsigned char donor[sizeof(talkman_cpp_chromatix_data)];
static const char *re16_value;

int __system_property_get(const char *key, char *value)
{
    const char *setting = strcmp(key, "persist.vendor.camera.talkman.re16.frontcpp") == 0 ?
        re16_value : "0";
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

static void read_fixture(const char *path, long offset, unsigned char *data)
{
    FILE *f = fopen(path, "rb");
    assert(f && !fseek(f, offset, SEEK_SET));
    assert(fread(data, 1, sizeof(donor), f) == sizeof(donor));
    fclose(f);
}

int main(int argc, char **argv)
{
    assert(argc == 7);
    re16_value = argv[1];
    read_fixture(argv[2], 0x3004, donor);
    memcpy(talkman_cpp_chromatix_data, donor, sizeof(donor));
    unsigned char windows[sizeof(donor)];
    read_fixture(argv[3], 0x47aa8, windows);
    if (atoi(argv[6])) {
        donor[ASF_CONTROL] = 0;
        talkman_cpp_chromatix_data[ASF_CONTROL] = 0;
    }
    const unsigned char *actual = load_chromatix();
    assert(actual == talkman_cpp_chromatix_data && load_chromatix() == actual);
    for (size_t byte = 0; byte < sizeof(donor); ++byte) {
        size_t asf_pos = byte - ASF_ROWS;
        size_t wnr_pos = byte - WNR_ROWS;
        int asf = atoi(argv[4]) && asf_pos < 6 * ASF_STRIDE && asf_pos % ASF_STRIDE < 0x9a8;
        int wnr = atoi(argv[5]) && wnr_pos < 6 * WNR_STRIDE && wnr_pos % WNR_STRIDE < 0xd8;
        assert(actual[byte] == (asf || wnr ? windows[byte] : donor[byte]));
    }
    printf("PASS CPP wrapper %s re16=%s ASF=%s WNR=%s\n", TALKMAN_CPP_NAME,
           re16_value, argv[4], argv[5]);
}
