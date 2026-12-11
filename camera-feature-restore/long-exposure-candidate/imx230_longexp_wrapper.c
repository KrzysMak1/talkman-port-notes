/* Experimental Talkman IMX230 exposure wrapper, disabled unless explicitly opted in.
 * The original Clark sensor library and its calibration remain loaded unchanged.
 * This file has not been installed or tested on the phone.
 */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <pthread.h>
#include <stdint.h>
#include <string.h>
#include <android/log.h>
#include <cutils/properties.h>
#include "clark_sensor_abi.h"

#define TAG "TalkmanLongExp"
#define ORIGINAL_PATH "/vendor/lib/libmmcamera_mot_imx230_clark.so"
#define ENABLE_PROPERTY "persist.camera.talkman.longexp"
#define ORIGINAL_MAX_LINES 65515U
/* 398407 * 6024 / 600 MHz = 4.00000628 s, conservative across Clark modes. */
#define EXPERIMENTAL_MAX_LINES 398407U
#define MAX_SHIFT 7U
#define MAX_CALLER_ENTRIES 700U

static pthread_once_t initialize_once = PTHREAD_ONCE_INIT;
static void *original_handle;
static struct ducati_sensor_lib *original_library;
static int (*original_fill)(uint32_t, uint32_t, uint32_t, uint32_t,
        int32_t, uint32_t, struct ducati_setting *);
__attribute__((visibility("default"))) void *sensor_open_lib(void);

/* Retain the caller's allocation and ownership. The selected sensor_modules ELF
 * allocates 0x15e0 bytes (=700*8) and validates 1..700 entries before writing/freeing.
 */
static int fill_long_exposure(uint32_t gain, uint32_t digital_gain,
        uint32_t requested_lines, uint32_t requested_frame_lines,
        int32_t luma, uint32_t hdr, struct ducati_setting *setting)
{
    if (setting == NULL || setting->regs == NULL || original_fill == NULL
            || requested_lines == 0 || requested_lines > EXPERIMENTAL_MAX_LINES) {
        return -EINVAL;
    }
    /* HDR exposure multiplexing needs separate validation. Leave it unsupported
     * for a long request rather than silently programming a single-exposure mode.
     */
    if (hdr != 0 && requested_lines > ORIGINAL_MAX_LINES) return -ENOTSUP;

    uint32_t shift = 0;
    uint32_t lines = requested_lines;
    uint32_t frame_lines = requested_frame_lines;
    const uint32_t margin = original_library->exposure_addresses.margin;
    for (;;) {
        uint32_t factor = 1U << shift;
        lines = (requested_lines + factor - 1U) / factor;
        frame_lines = (uint32_t)(((uint64_t)requested_frame_lines + factor - 1U) / factor);
        if (frame_lines < lines + margin) frame_lines = lines + margin;
        if (lines <= ORIGINAL_MAX_LINES && frame_lines <= 65535U) break;
        if (++shift > MAX_SHIFT) return -ERANGE;
    }

    int result = original_fill(gain, digital_gain, lines, frame_lines, luma, hdr, setting);
    if (result < 0) return result;
    /* The exact selected ELF emits fourteen registers. Stop if the ABI/library
     * differs; do not extend an unverified result or replace its buffer pointer.
     */
    if (setting->size != 14 || setting->size + 3U > MAX_CALLER_ENTRIES
            || setting->addr_type != 2 || setting->data_type != 1
            || setting->regs[0].address != 0x0340 || setting->regs[1].address != 0x0341
            || setting->regs[2].address != 0x0202 || setting->regs[3].address != 0x0203) {
        __android_log_print(ANDROID_LOG_ERROR, TAG, "Unexpected original fill ABI; reject");
        return -EINVAL;
    }

    uint16_t count = setting->size;
    memmove(setting->regs + 2, setting->regs, count * sizeof(setting->regs[0]));
    /* Group hold is present in the original IMX230 library. Register 0x3028 and
     * the scaling relation are from the manufacturer's published IMX230 driver.
     * A zero shift on every short request also provides an explicit exit path.
     */
    setting->regs[0] = (struct ducati_reg){0x0104, 1, 0};
    setting->regs[1] = (struct ducati_reg){0x3028, (uint16_t)shift, 0};
    setting->regs[count + 2] = (struct ducati_reg){0x0104, 0, 0};
    setting->size = count + 3;
    __android_log_print(ANDROID_LOG_INFO, TAG,
            "EXPERIMENTAL fill requested_lines=%u requested_fll=%u shift=%u"
            " coarse=%u fll=%u effective_lines=%u entries=%u",
            requested_lines, requested_frame_lines, shift, lines, frame_lines,
            lines << shift, setting->size);
    return 0;
}

static int expected_library(struct ducati_sensor_lib *lib, uintptr_t base)
{
    if (lib == NULL || (uintptr_t)lib != base + 0x6008U) return 0;
    return strcmp(lib->slave.sensor, "mot_imx230") == 0
        && lib->slave.write_address == 0x20
        && lib->aec.max_linecount == ORIGINAL_MAX_LINES
        && lib->aec.max_gain == 126.78125f && lib->aec.max_analog_gain == 8.0f
        && lib->exposure_addresses.integration == 0x0202
        && lib->exposure_addresses.gain == 0x0204
        && lib->exposure_addresses.margin == 20
        && lib->modes.count == 7
        && lib->modes.mode[0].width == 5344 && lib->modes.mode[0].height == 4016
        && lib->modes.mode[0].line_length == 6024 && lib->modes.mode[0].vt_clock == 600000000U
        && (uintptr_t)lib->exposure.calculate == base + 0x10e9U
        && (uintptr_t)lib->exposure.fill == base + 0x125dU
        && lib->group_on.size == 1 && lib->group_off.size == 1
        && lib->group_on.regs != NULL && lib->group_off.regs != NULL
        && lib->group_on.regs[0].address == 0x0104 && lib->group_on.regs[0].value == 1
        && lib->group_off.regs[0].address == 0x0104 && lib->group_off.regs[0].value == 0;
}

static void initialize(void)
{
    original_handle = dlopen(ORIGINAL_PATH, RTLD_NOW | RTLD_LOCAL);
    if (original_handle == NULL) {
        __android_log_print(ANDROID_LOG_ERROR, TAG, "dlopen original failed: %s", dlerror());
        return;
    }
    struct ducati_sensor_lib *(*open_original)(void) =
            (struct ducati_sensor_lib *(*)(void))dlsym(original_handle, "sensor_open_lib");
    if (open_original == NULL) {
        __android_log_print(ANDROID_LOG_ERROR, TAG, "Original sensor_open_lib missing");
        return;
    }
    if ((void *)open_original == (void *)sensor_open_lib) {
        __android_log_print(ANDROID_LOG_ERROR, TAG, "Original path resolved to wrapper; reject recursion");
        return;
    }
    original_library = open_original();
    char enabled[PROPERTY_VALUE_MAX];
    property_get(ENABLE_PROPERTY, enabled, "0");
    if (strcmp(enabled, "1") != 0) {
        __android_log_print(ANDROID_LOG_INFO, TAG, "Disabled; return original unchanged");
        return;
    }
    Dl_info info;
    memset(&info, 0, sizeof(info));
    if (!dladdr((void *)open_original, &info)
            || !expected_library(original_library, (uintptr_t)info.dli_fbase)) {
        __android_log_print(ANDROID_LOG_ERROR, TAG, "ABI validation failed; original unchanged");
        return;
    }
    original_fill = original_library->exposure.fill;
    original_library->exposure.fill = fill_long_exposure;
    /* The calculate function preserves a uint32 line_count unchanged, and the
     * proven caller preserves it to fill. This cap must NEVER change alone.
     */
    original_library->aec.max_linecount = EXPERIMENTAL_MAX_LINES;
    __android_log_print(ANDROID_LOG_WARN, TAG,
            "EXPERIMENTAL enabled max_linecount=%u; hardware timing unvalidated",
            EXPERIMENTAL_MAX_LINES);
}

__attribute__((visibility("default"))) void *sensor_open_lib(void)
{
    pthread_once(&initialize_once, initialize);
    return original_library;
}
