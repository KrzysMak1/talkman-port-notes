#!/usr/bin/env python3
"""Exercise the actual control predicates in small native harnesses."""
from pathlib import Path
import re
import subprocess
import sys

out = Path(__file__).resolve().parents[1]
src = out / "src/android-19"
device = src / "device/msft/talkman/camera"
directory = Path(sys.argv[1])


def verify(name, source):
    file = directory / (name + ".c")
    file.write_text(source)
    binary = file.with_suffix("")
    subprocess.run(["cc", "-std=c11", "-Wall", "-Wextra", "-Werror", file, "-o", binary], check=True)
    subprocess.run([binary], check=True)
    print(f"PASS {name}")


hal = (device / "QCamera2/HAL3/QCamera3HWI.cpp").read_text()
hal_gate, = re.findall(r"^static bool talkmanCppTuningEnabled.*?^}", hal, re.M | re.S)
verify("cpp-property", r'''
#include <assert.h>
#include <stdbool.h>
#include <string.h>
#define PROPERTY_VALUE_MAX 32
static const char *input;
static int property_get(const char *key, char *out, const char *fallback)
{
    assert(key && *key);
    strcpy(out, input && *input ? input : fallback);
    return strlen(out);
}
''' + hal_gate + r'''
int main(void)
{
    const char *values[] = {NULL, "", "0", "1", "2", "3", "02", " 2", "true", "-1"};
    for (unsigned i = 0; i < sizeof(values) / sizeof(values[0]); ++i) {
        input = values[i];
        assert(talkmanCppTuningEnabled("persist.camera.talkman.winasf") == (i == 3 || i == 4));
    }
}
''')
assert hal.count('talkmanCppTuningEnabled("persist.camera.talkman.winasf")') == 3

start = hal.index("    mOwnerNoiseProfile = -1;")
end = hal.index("\n\n    rc =", start)
verify("owner-noise", r'''
#include <assert.h>
#include <stdbool.h>
#include <string.h>
enum { CAM_POSITION_BACK, CAM_POSITION_FRONT, CAM_POSITION_EXTERNAL };
static int property, profile, calls;
static int property_get_int32(const char *key, int fallback)
{
    assert(!strcmp(key, "persist.camera.talkman.ownernoise") && fallback == 0);
    return property;
}
static int talkman_owner_noise_profile(bool front)
{
    ++calls;
    return profile < 0 ? -1 : (front ? 1 : 0);
}
#define ALOGI(...) ((void)0)
#define auto int
static int open_profile(int position)
{
    int mCameraId = 0, mOwnerNoiseProfile = 9;
    struct camera { int position; } capability = {position}, *gCamCapability[] = {&capability};
''' + hal[start:end] + r'''
    return mOwnerNoiseProfile;
}
int main(void)
{
    assert(open_profile(CAM_POSITION_BACK) == -1 && calls == 0);
    property = 2;
    assert(open_profile(CAM_POSITION_BACK) == -1 && calls == 0);
    property = 1;
    assert(open_profile(CAM_POSITION_EXTERNAL) == -1 && calls == 0);
    assert(open_profile(CAM_POSITION_BACK) == 0 && calls == 1);
    assert(open_profile(CAM_POSITION_FRONT) == 1 && calls == 2);
    profile = -1;
    assert(open_profile(CAM_POSITION_FRONT) == -1 && calls == 3);
}
''')

aec = (device / "windows_aec/aec_live.c").read_text()
start = aec.index(" uint32_t led_mode=")
end = aec.index("\n if(fallback!=s->fallback)", start)
verify("flash-aec-route", r'''
#include <assert.h>
#include <stdint.h>
#include <string.h>
#define PROP_VALUE_MAX 32
static const char *input;
static int __system_property_get(const char *key, char *value)
{
    assert(!strcmp(key, "persist.camera.talkman.flashnative"));
    strcpy(value, input);
    return strlen(value);
}
static uint32_t get32(const unsigned *mode, unsigned offset)
{
    assert(offset == 0x1254);
    return *mode;
}
static unsigned choose(unsigned mode, int profile, int selected, int active,
                       int manual, int flash, int available)
{
    const unsigned *ctx = &mode;
    struct state { int active, manual; } state = {active, manual}, *s = &state;
    const void *r = available ? s : NULL;
''' + aec[start:end] + r'''
    return fallback;
}
int main(void)
{
    input = "0";
    assert(choose(1, 0, 2, 1, 0, 0, 1) == 0);
    assert(choose(1, 0, 2, 1, 0, 1, 1) == 4);
    input = "1";
    assert(choose(1, 0, 2, 1, 0, 0, 1) == 6);
    assert(choose(2, 0, 2, 1, 0, 0, 1) == 6);
    assert(choose(2, 1, 2, 1, 0, 0, 1) == 0);
    assert(choose(0, 0, 2, 1, 0, 0, 1) == 0);
    assert(choose(1, 0, 2, 1, 1, 0, 1) == 3);
    assert(choose(1, 0, 1, 1, 0, 0, 1) == 1);
    assert(choose(1, 0, 2, 0, 0, 0, 1) == 2);
    assert(choose(0, 0, 2, 1, 0, 0, 0) == 5);
}
''')

af = (device / "windows_af/af_live_bridge.c").read_text()
done, = re.findall(r"^void talkman_af_done.*?^}", af, re.M | re.S)
gate, = re.findall(r"^  phase\.motor=.*?;$", af, re.M)
verify("pdaf-dac-ack", r'''
#include <assert.h>
#include <stdint.h>
struct af_live {
    int physical_ack, pd_motor, frame_gate;
    unsigned physical;
};
static struct af_live data = {.pd_motor=1, .frame_gate=1};
static int guard;
#define pthread_mutex_lock(lock) ((void)(lock))
#define pthread_mutex_unlock(lock) ((void)(lock))
static uint32_t get32(const uint32_t *p, unsigned off) { return p[off / 4]; }
static struct af_live *find(void *obj, int create) { assert(obj && !create); return &data; }
static void native(void *obj, int success) { (void)obj; (void)success; }
static int allowed(struct af_live *s)
{
    struct { int motor; } phase;
''' + gate + r'''
    return phase.motor;
}
''' + done + r'''
int main(void)
{
    uint32_t obj[0x3508 / 4] = {0};
    obj[0x3504 / 4] = 999;
    talkman_af_done(obj, 1, native);
    assert(!allowed(&data));
    obj[0x3500 / 4] = 1;
    talkman_af_done(obj, 1, native);
    assert(allowed(&data) && data.physical == 999);
    data.pd_motor = 0;
    assert(!allowed(&data));
    data.pd_motor = 1;
    data.frame_gate = 0;
    assert(!allowed(&data));
    data.frame_gate = 1;
    talkman_af_done(obj, 0, native);
    assert(!allowed(&data));
    obj[0x3504 / 4] = 1482;
    talkman_af_done(obj, 1, native);
    assert(!allowed(&data));
}
''')

kernel = (src / "kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/msm_sensor.c").read_text()
identity, = re.findall(r"^static void msm_sensor_winmodes_identity.*?^}", kernel, re.M | re.S)
verify("smia-identity", r'''
#include <assert.h>
#include <stdint.h>
#include <stdarg.h>
#include <stdio.h>
#include <string.h>
#define MSM_CAMERA_I2C_WORD_DATA 2
#define MSM_CAMERA_I2C_BYTE_DATA 1
struct msm_camera_i2c_client;
struct ops {
    int (*i2c_read)(struct msm_camera_i2c_client *, unsigned, uint16_t *, unsigned);
};
struct msm_camera_i2c_client { const struct ops *i2c_func_tbl; };
static char report[128];
static unsigned count, revision, manufacturer;
static int model_rc;
static void pr_info(const char *format, ...)
{
    va_list ap;
    va_start(ap, format);
    vsnprintf(report, sizeof(report), format, ap);
    va_end(ap);
}
static int read_i2c(struct msm_camera_i2c_client *client, unsigned address,
                    uint16_t *value, unsigned width)
{
    assert(client && count < 3);
    const unsigned addresses[] = {0, 2, 3};
    assert(address == addresses[count++]);
    if (address == 0) {
        assert(width == MSM_CAMERA_I2C_WORD_DATA);
        *value = 0xeaca;
        return model_rc;
    }
    assert(width == MSM_CAMERA_I2C_BYTE_DATA);
    *value = address == 2 ? revision : manufacturer;
    return 0;
}
''' + identity + r'''
int main(void)
{
    const struct ops functions = {read_i2c};
    struct msm_camera_i2c_client client = {&functions};
    manufacturer = 0x0a;
    revision = 5;
    msm_sensor_winmodes_identity(&client, "mot_imx230");
    assert(count == 3 && strstr(report, "dcc=0AEACA05"));
    count = 0;
    revision = 1;
    msm_sensor_winmodes_identity(&client, "mot_imx230");
    assert(count == 3 && strstr(report, "dcc=0AEACA01"));
    count = 0;
    model_rc = -5;
    msm_sensor_winmodes_identity(&client, "mot_imx230");
    assert(count == 3 && strstr(report, "status=unavailable") && !strstr(report, "dcc="));
    count = 0;
    model_rc = 0;
    manufacturer = 0xff;
    msm_sensor_winmodes_identity(&client, "mot_imx230");
    assert(count == 3 && strstr(report, "status=unavailable") && !strstr(report, "dcc="));
}
''')
