#!/bin/bash
set -euo pipefail
stage=$(cd "$(dirname "$0")" && pwd)
cd "$stage/../../../.."
device=android-19/device/msft/talkman
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cat >"$tmp/session.c" <<'C'
#include <assert.h>
#include <string.h>
#define PROP_VALUE_MAX 92
#define LOG(...) ((void)0)
static const char *prop="";
static int writes,active,fail;
static int __system_property_get(const char *k,char *v){
 assert(!strcmp(k,"persist.vendor.camera.talkman.re16.camcpu"));
 strcpy(v,prop);
 return strlen(v);
}
static int __system_property_set(const char *k,const char *v){
 assert(!strcmp(k,"vendor.camera.talkman.streaming"));
 writes++;
 if(fail)return -1;
 active=!strcmp(v,"1");
 return 0;
}
#include "camera_cpu.h"
int main(void){
 talkman_cpu_streams(1);talkman_cpu_streams(0);
 prop="10";talkman_cpu_streams(1);talkman_cpu_streams(0);
 assert(!writes);
 prop="1";talkman_cpu_streams(1);talkman_cpu_streams(2);talkman_cpu_streams(1);
 assert(writes==1 && active);
 prop="0";talkman_cpu_streams(0);talkman_cpu_streams(0);
 assert(writes==2 && !active);
 prop="1";fail=1;talkman_cpu_streams(1);assert(!active);
 fail=0;talkman_cpu_streams(1);assert(active);
 fail=1;talkman_cpu_streams(0);assert(active);
 fail=0;talkman_cpu_streams(0);assert(!active);
 struct talkman_cpu_port port={0};
 talkman_cpu_event(&port,0x10001,1);
 talkman_cpu_event(&port,0x10001,1);
 talkman_cpu_event(&port,0x10002,1);
 assert(port.count==2);
 talkman_cpu_event(&port,0x10001,0);
 assert(port.count==1 && port.ids[0]==0x10002);
 talkman_cpu_event(&port,0x20001,1);
 talkman_cpu_event(&port,0x10002,0);
 assert(port.count==1 && port.ids[0]==0x20001);
 talkman_cpu_event(&port,0x20001,0);
 assert(port.count==0);
}
C
cc -std=c11 -Wall -Wextra -Werror -I"$device/camera/windows_awb" "$tmp/session.c" -o "$tmp/session"
"$tmp/session"
python3 - "$device" <<'PY'
from pathlib import Path
import sys
d=Path(sys.argv[1])
rc=(d/'rootdir/etc/init.talkman.camera.rc').read_text()
assert 'writepid /dev/cpuset/system-background/tasks /dev/cpuset/talkman-camera/tasks' in rc
assert 'onrestart setprop vendor.camera.talkman.streaming 0' in rc
assert 'write /dev/cpuset/talkman-camera/mems 0' in rc
assert 'write /dev/cpuset/system-background' not in rc
assert 'write /dev/cpuset/foreground' not in rc
key='persist.vendor.camera.talkman.re16.camcpu'
runtime='vendor.camera.talkman.streaming'
def mask(prop,stream,changed,old):
    for line in rc.splitlines():
        if line.startswith('on '):
            terms=[t.split('=',1) for t in line[3:].replace('property:','').split(' && ') if '=' in t]
            matches=any(k==changed for k,v in terms) and all(v in ('*',{key:prop,runtime:stream}[k]) for k,v in terms)
        if line.startswith('    write /dev/cpuset/talkman-camera/cpus ') and matches:
            old=line.split()[-1]
    return old
for enabled in ('0','1','invalid'):
    want='0-2,4-5' if enabled=='1' else '0-2'
    assert mask(enabled,'1',runtime,'0-2')==want
    assert mask(enabled,'0',runtime,want)=='0-2'
    assert mask(enabled,'1',key,'0-2,4-5')==want
assert mask('1','0',key,'0-2')=='0-2'
src=(d/'camera/windows_awb/windows_awb_bridge.c').read_text()
assert 'talkman_cpu_event(&s->cpu,identity,type==1)' in src
assert 'ports[i].cpu.count=0;update_cpu_streams();' in src
assert 'int result=observe_3a(port,event);' in src and 'if((type==1&&result)||type==2)' in src
assert 'clear_stream(ports+i)' in src
print('PASS camcpu defaults, overlap, last close, property errors, init masks and restart')
PY
