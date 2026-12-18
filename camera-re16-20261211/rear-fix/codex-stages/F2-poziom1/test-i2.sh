#!/bin/bash
set -euo pipefail
stage=$(cd "$(dirname "$0")" && pwd)
cd "$stage/../../../.."
cam=android-19/device/msft/talkman/camera
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cat >"$tmp/start.c" <<'C'
#include <assert.h>
#include <string.h>
#define PROP_VALUE_MAX 92
static const char *win, *front, *rear;
static int __system_property_get(const char *k,char *v){
 const char *p=!strcmp(k,"persist.vendor.camera.talkman.re16.winstartdrop")?win:
    !strcmp(k,"persist.vendor.camera.talkman.re16.frontstart")?front:
    !strcmp(k,"persist.vendor.camera.talkman.re16.rearstart")?rear:NULL;
 assert(p);
 strcpy(v,p);
 return strlen(p);
}
#include "start_policy.h"
int main(void){
 const char *values[]={"","0","bogus","1","on","true","yes","y"};
 for(unsigned i=0;i<8;i++)for(unsigned bits=0;bits<4;bits++){
  win=values[i];front=bits&1?"1":"0";rear=bits&2?"1":"0";
  assert(talkman_legacy_start(1)==(i<3 && (bits&1)));
  assert(talkman_legacy_start(0)==(i<3 && (bits&2)));
 }
}
C
cc -std=c11 -Wall -Wextra -Werror -I"$cam/windows_aec" "$tmp/start.c" -o "$tmp/start"
"$tmp/start"
for path in windows_aec/{aec_live,native_controls} windows_awb/{original_awb_worker,windows_awb_bridge} windows_lsc/lsc_isp_bridge; do
    grep -q 'talkman_legacy_start(' "$cam/$path.c"
    if grep -Eq 'TALKMAN_(FRONT|REAR)_START_PROPERTY' "$cam/$path.c"; then exit 1; fi
done
grep -q 'original_library->frame_skip = 0;' "$cam/sensors/imx230_long_exposure/imx230_longexp_wrapper.c"
echo 'PASS start policy: 64 combinations and all five consumers'
bash "$stage/../E2-front-start/test-winstartdrop.sh"
