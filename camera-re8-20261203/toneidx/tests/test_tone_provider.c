#include <assert.h>
#include <dlfcn.h>
#include "windows_tone_index.h"

static const char *property = "";
static int loaded, exported, provider_status;
static unsigned opens, closes, reads;
static struct windows_tone_sample response;
static int handle;

int __system_property_get(const char *name, char *out)
{
    assert(!strcmp(name, TALKMAN_TONE_INDEX_PROPERTY));
    strcpy(out, property);
    return strlen(out);
}

void *__wrap_dlopen(const char *name, int flags)
{
    assert(!strcmp(name, "/vendor/lib/libtalkman_windows_af.so"));
    assert((flags & (RTLD_NOW | RTLD_NOLOAD)) == (RTLD_NOW | RTLD_NOLOAD));
    ++opens;
    return loaded ? &handle : NULL;
}

static int sample(unsigned profile, uint32_t session, uint32_t frame,
                  struct windows_tone_sample *out)
{
    assert(profile == 0 && session == 0x30000 && frame == 100);
    ++reads;
    *out = response;
    return provider_status;
}

void *__wrap_dlsym(void *lib, const char *name)
{
    assert(lib == &handle);
    assert(!strcmp(name, "talkman_windows_aec_tone_sample_v1"));
    return exported ? sample : NULL;
}

int __wrap_dlclose(void *lib)
{
    assert(lib == &handle);
    ++closes;
    return 0;
}

int main(void)
{
    struct tone_aec aec = {.frame = 100, .index = 374, .settled = 1, .gain = 4};
    struct windows_tone_sample out = {.index = -1};
    const uint32_t session = 0x30000;
    const uint64_t now = 1000000;
    response = (struct windows_tone_sample){
        .epoch = 7, .time_us = now - 10000, .session = session,
        .profile = 0, .aec_frame = 100, .source_frame = 97, .index = 119,
        .gain_q8 = 513, .count = 27,
    };
    assert(!talkman_tone_sample(0, session, &aec, now, &out));
    property = "10";
    assert(!talkman_tone_sample(0, session, &aec, now, &out));
    property = "1";
    assert(!talkman_tone_sample(2, session, &aec, now, &out));
    assert(opens == 0 && out.index == -1);

    assert(!talkman_tone_sample(0, session, &aec, now, &out));
    loaded = 1;
    assert(!talkman_tone_sample(0, session, &aec, now, &out));
    exported = 1;
    provider_status = 1;
    assert(!talkman_tone_sample(0, session, &aec, now, &out));
    provider_status = 0;
    --response.aec_frame;
    assert(!talkman_tone_sample(0, session, &aec, now, &out));
    assert(reads == 2 && out.index == -1);
    ++response.aec_frame;
    assert(talkman_tone_sample(0, session, &aec, now, &out));
    assert(out.index == 119 && out.source_frame == 97 && out.epoch == 7);
    assert(reads == 3 && opens == 5 && closes == 4);
    return 0;
}
