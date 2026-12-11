#include <android/log.h>
#include <cutils/properties.h>
#include <string.h>

#include "clark_sensor_abi.h"

void talkman_winmodes_install(struct ducati_sensor_lib *lib, uintptr_t base);
int talkman_apply_windows_geometry(struct ducati_sensor_lib *lib);

static unsigned properties;

static int same(const char *a, const char *b)
{
    while (*a && *a == *b) {
        ++a;
        ++b;
    }
    return *a == *b;
}

int8_t property_get_bool(const char *key, int8_t fallback)
{
    if (same(key, "persist.camera.talkman.winmodes"))
        return (properties & 1u) != 0;
    if (same(key, "persist.camera.talkman.fullraw"))
        return (properties & 2u) != 0;
    return fallback;
}

int __android_log_print(int priority, const char *tag, const char *format, ...)
{
    (void)priority;
    (void)tag;
    (void)format;
    return 0;
}

int memcmp(const void *left, const void *right, size_t count)
{
    const unsigned char *a = left, *b = right;
    for (size_t i = 0; i < count; ++i)
        if (a[i] != b[i])
            return (int)a[i] - (int)b[i];
    return 0;
}

int strcmp(const char *left, const char *right)
{
    return !same(left, right);
}

void *memcpy(void *target, const void *source, size_t count)
{
    unsigned char *out = target;
    const unsigned char *in = source;
    for (size_t i = 0; i < count; ++i)
        out[i] = in[i];
    return target;
}

int run_picker_probe(struct ducati_sensor_lib *lib, uintptr_t base, unsigned bits)
{
    properties = bits;
    if ((bits & 4u) && talkman_apply_windows_geometry(lib))
        return 1;
    talkman_winmodes_install(lib, base);
    return 0;
}
