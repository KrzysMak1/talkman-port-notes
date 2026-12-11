/* Exercise the compiled worker adapter through the existing Unicorn PE map. */
#include <stdlib.h>
#include <stdint.h>
#include <string.h>

typedef uintptr_t (*f1)(uintptr_t);
#define FN(t, a) ((t)((uintptr_t)(a) | 1u))
static uint32_t fnv(const void *p, size_t size)
{
    const uint8_t *bytes = p;
    uint32_t value = 2166136261u;
    for (size_t i = 0; i < size; ++i)
        value = (value ^ bytes[i]) * 16777619u;
    return value;
}

#include "original_tone_shadow.h"

static struct tone_shadow storage, *shadow;
static struct talkman_aec_reply reply;
static unsigned gates;

void *calloc(size_t count, size_t size)
{
    return count == 1 && size == sizeof(storage) ? &storage : NULL;
}

int __system_property_get(const char *name, char *value)
{
    const unsigned diagnostic = name[sizeof("persist.camera.talkman.wintoneidx") - 1] != 0;
    value[0] = '0' + ((gates >> diagnostic) & 1);
    value[1] = 0;
    return 1;
}

int __android_log_print(int priority, const char *tag, const char *fmt, ...)
{
    (void)priority;
    (void)tag;
    (void)fmt;
    return 0;
}

void tone_test_frame(const struct talkman_aec_request *q, unsigned mask)
{
    gates = mask;
    original_tone_shadow_frame(&shadow, q, &reply);
}
