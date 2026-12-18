#!/bin/bash
set -euo pipefail
stage=$(cd "$(dirname "$0")" && pwd)
cd "$stage/../../../.."
scratch=$(mktemp -d)
trap 'python3 -c "import shutil, sys; shutil.rmtree(sys.argv[1])" "$scratch"' EXIT
mkdir "$scratch"/cutils "$scratch"/log
cat >"$scratch/cutils/properties.h" <<'STUB'
#include <stdbool.h>
#include <stdlib.h>
#include <string.h>
#define PROPERTY_VALUE_MAX 92
static inline int property_get(const char *key, char *out, const char *fallback) {
    (void)key; (void)fallback; *out = 0; return 0;
}
static inline bool property_get_bool(const char *key, bool fallback) {
    const char *value = getenv("E2_WINSTARTDROP");
    if (strcmp(key, "persist.vendor.camera.talkman.re16.winstartdrop") || !value) {
        return fallback;
    }
    return strcmp(value, "1") == 0;
}
STUB
cat >"$scratch/log/log.h" <<'STUB'
#include <stdio.h>
#define ALOGI(...) ((void)sizeof(printf(__VA_ARGS__)))
#define ALOGW(...) ((void)sizeof(printf(__VA_ARGS__)))
STUB
cat >"$scratch/check.c" <<'CASE'
#include <assert.h>
#include <stdlib.h>
#include "ducati_clark_abi.h"

void *sensor_open_lib(void);

int main(int argc, char **argv)
{
    assert(argc == 2);
    const struct ducati_sensor_lib *sensor = sensor_open_lib();
    assert(sensor->hdr_frame_skip == 0);
    assert(sensor->pipeline_delay == 2);
    assert(sensor->frame_skip == atoi(argv[1]));
}
CASE
sensor=android-19/device/msft/talkman/camera/sensors/ducati
cc -std=c11 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Werror -pthread \
   '-D_Static_assert(...)=' -Wno-sign-compare -Wno-unused-variable \
   -I"$scratch" -I"$sensor" "$scratch/check.c" "$sensor/ducati_lib.c" -o "$scratch/check"
env -u E2_WINSTARTDROP "$scratch/check" 3
E2_WINSTARTDROP=0 "$scratch/check" 3
E2_WINSTARTDROP=1 "$scratch/check" 0
echo 'PASS Ducati unchanged at unset/0, Windows initial skip at 1'
