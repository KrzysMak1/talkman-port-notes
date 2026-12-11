/* Entry point for the ARM32 offline test. The mode tables come from Clark. */
#include "imx230_longexp_wrapper.c"

static unsigned test_properties;

int8_t property_get_bool(const char *key, int8_t fallback)
{
    if (!strcmp(key, "persist.camera.talkman.pdafprobe"))
        return (test_properties & 1) != 0;
    if (!strcmp(key, "persist.camera.talkman.pdafbottom"))
        return (test_properties & 2) != 0;
    return fallback;
}

int __android_log_print(int priority, const char *tag, const char *format, ...)
{
    (void)priority;
    (void)tag;
    (void)format;
    return 0;
}

int strcmp(const char *left, const char *right)
{
    while (*left && *left == *right) {
        ++left;
        ++right;
    }
    return (unsigned char)*left - (unsigned char)*right;
}

void *memcpy(void *target, const void *source, size_t count)
{
    unsigned char *out = target;
    const unsigned char *in = source;
    for (size_t i = 0; i < count; ++i)
        out[i] = in[i];
    return target;
}

int run_pdaf_probe(struct ducati_sensor_lib *lib, unsigned properties)
{
    test_properties = properties;
    enable_pdaf_probe(lib, (properties & 1) != 0, (properties & 2) != 0);
    return 0;
}
