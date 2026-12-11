#!/usr/bin/env bash
set -euo pipefail

out=$(cd -- "$(dirname -- "$0")/.." && pwd)
cd "$out/../.."
tree=$PWD/android-19
i=$tree/out/soong/.intermediates
product=$tree/out/target/product/talkman
build=$out/tests/build
src=$out/src/android-19
mkdir -p "$build/java"
export TMPDIR="$build"

for p in "$out"/patches/*.patch; do
    patch -p1 --dry-run --fuzz=0 < "$p"
done

c=$src/device/msft/talkman/telephony
includes=$tree/device/msft/talkman/telephony/include
cc -std=c11 -Wall -Wextra -Werror -I "$c" "$out/tests/ca-replay.c"     "$c/ca_decode.c" -o "$build/ca-replay"
"$build/ca-replay"

clang=$tree/prebuilts/clang/host/linux-x86/clang-r416183b1/bin/clang
target=android_arm64_armv8-a_cortex-a53
bionic=$tree/bionic/libc
"$clang" --target=aarch64-linux-android30 -nostdlib -fPIE -pie -std=c11     -fuse-ld=lld -Wall -Wextra -Werror -Wl,--allow-shlib-undefined     -isystem "$bionic/include" -isystem "$bionic/kernel/uapi"     -isystem "$bionic/kernel/android/uapi" -isystem "$bionic/kernel/uapi/asm-arm64"     -I "$includes" "$i/bionic/libc/crtbegin_dynamic/$target/crtbegin_dynamic.o"     "$c/talkman_qmi_ca.c" "$c/ca_decode.c"     "$product/vendor/lib64/libqmi_cci.so" "$product/vendor/lib64/libqmiservices.so"     "$i/bionic/libc/libc/${target}_shared/libc.so"     "$i/bionic/libc/crtend_android/$target/obj/bionic/libc/arch-common/bionic/crtend.o"     -o "$build/talkman-qmi-ca"
readelf -d "$build/talkman-qmi-ca" | grep NEEDED

framework=$i/frameworks/base/framework/android_common/turbine-combined/framework.jar
telephony=$i/frameworks/opt/telephony/telephony-common/android_common/turbine-combined/telephony-common.jar
teleservice=$i/packages/services/Telephony/TeleService/android_common/combined/TeleService.jar
ims=$i/frameworks/opt/net/ims/ims-common/android_common/turbine-combined/ims-common.jar
"$tree/prebuilts/jdk/jdk11/linux-x86/bin/javac"     -J-Djava.io.tmpdir="$build" --release 11 -proc:none     -classpath "$framework:$telephony:$teleservice:$ims" -d "$build/java"     "$src/packages/services/Telephony/src/com/android/phone/TelephonyShellCommand.java"

aapt=$tree/out/host/linux-x86/bin/aapt2
overlay=$src/device/msft/talkman/rro/TetheringNoBpf
base=$product/system/apex/com.android.tethering/priv-app/Tethering/Tethering.apk
"$aapt" compile --dir "$overlay/res" -o "$build/overlay.zip"
"$aapt" link --no-resource-deduping --no-resource-removal     --manifest "$overlay/AndroidManifest.xml" -I "$product/system/framework/framework-res.apk"     -o "$build/overlay.apk" "$build/overlay.zip"
"$aapt" dump resources "$base" | grep -A1 'bool/config_tether_enable_bpf_offload'
"$aapt" dump resources "$build/overlay.apk" | grep -A1 'bool/config_tether_enable_bpf_offload'
idmap=$tree/out/host/linux-x86/bin/idmap2
if [[ -x $idmap ]]; then
    "$idmap" create --target-apk-path "$base" --overlay-apk-path "$build/overlay.apk" \
        --idmap-path "$build/tethering.idmap" --policy product
    "$idmap" dump --idmap-path "$build/tethering.idmap" |
        grep 'bool/config_tether_enable_bpf_offload -> bool/config_tether_enable_bpf_offload'
fi
python3 -B "$out/tests/replay.py"
