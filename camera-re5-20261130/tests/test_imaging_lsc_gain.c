/* Exercise the real bridge's gain selection with its two sensor exports. */
#define _GNU_SOURCE
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <dlfcn.h>

void *test_dlopen(const char *path, int flags);
void *test_dlsym(void *handle, const char *name);
int test_dlclose(void *handle);

#define dlopen test_dlopen
#define dlsym test_dlsym
#define dlclose test_dlclose
#define __system_property_get test_property_get
#include "lsc_isp_bridge.c"
#undef dlopen
#undef dlsym
#undef dlclose
#undef __system_property_get

static uint32_t legacy = 604;
static uint64_t components = ((uint64_t)601 << 32) | 257;
static unsigned component_lookups;
static const char *property_value = "0";
static int missing_components;
static uint32_t legacy_getter(void) { return legacy; }
static uint64_t component_getter(void) { return components; }

void *test_dlopen(const char *path, int flags)
{
    assert(strstr(path, "libmmcamera_mot_imx230_longexp.so") ||
           strstr(path, "libmmcamera_ducati.so"));
    assert(flags & RTLD_NOLOAD);
    return (void *)(uintptr_t)1;
}

void *test_dlsym(void *handle, const char *name)
{
    assert(handle == (void *)(uintptr_t)1);
    if (!strcmp(name, "talkman_sensor_components_q8")) {
        component_lookups++;
        return missing_components ? NULL : (void *)component_getter;
    }
    assert(!strcmp(name, "talkman_sensor_gain_q8") || !strcmp(name, "talkman_ducati_gain_q8"));
    return (void *)legacy_getter;
}

int test_dlclose(void *handle)
{
    assert(handle == (void *)(uintptr_t)1);
    return 0;
}

int test_property_get(const char *key, char *value)
{
    assert(!strcmp(key, "persist.camera.talkman.winlscgain"));
    strcpy(value, property_value);
    return (int)strlen(value);
}

int main(void)
{
    int windows_used;
    assert(measured_gain_q8(0, &windows_used) == 604 && !windows_used && !component_lookups);
    property_value = "";
    assert(measured_gain_q8(0, &windows_used) == 604 && !windows_used && !component_lookups);
    property_value = "true";
    assert(measured_gain_q8(0, &windows_used) == 604 && !windows_used && !component_lookups);
    property_value = "1";
    assert(measured_gain_q8(1, &windows_used) == 604 && !windows_used && !component_lookups);
    assert(measured_gain_q8(0, &windows_used) == 603 && windows_used && component_lookups == 1);
    assert(measured_gain_q8(0, NULL) == 603);
    components = ((uint64_t)256 << 32) | 256;
    assert(measured_gain_q8(0, &windows_used) == 256 && windows_used);
    components = ((uint64_t)2048 << 32) | 4096;
    assert(measured_gain_q8(0, &windows_used) == 32768 && windows_used);
    components = ((uint64_t)2048 << 32) | 65535;
    assert(measured_gain_q8(0, &windows_used) == 604 && !windows_used);
    components = ((uint64_t)255 << 32) | 65535;
    assert(measured_gain_q8(0, &windows_used) == 604 && !windows_used);
    components = ((uint64_t)2049 << 32) | 256;
    assert(measured_gain_q8(0, &windows_used) == 604 && !windows_used);
    components = ((uint64_t)601 << 32) | 255;
    assert(measured_gain_q8(0, &windows_used) == 604 && !windows_used);
    missing_components = 1;
    assert(measured_gain_q8(0, &windows_used) == 604 && !windows_used);
    puts("PASS rear Windows LSC Q8 gain, default/front and invalid/missing export fallback");
    return 0;
}
