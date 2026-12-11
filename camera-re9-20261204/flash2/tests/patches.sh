#!/usr/bin/env bash
set -euo pipefail
out=$(cd "$(dirname "$0")/.." && pwd)
cd "$out/../.."
app=lumia-camera-app/opencamera/app
camera=android-19/device/msft/talkman/camera
java="$app/src/main/java/net/sourceforge/opencamera/cameracontroller"
test="$app/src/test/java/net/sourceforge/opencamera/cameracontroller/LumiaPrecaptureTest.java"
hal="$camera/QCamera2/HAL3/QCamera3HWI.cpp"
aec="$camera/windows_aec/aec_live.c"
mkdir -p "$out/patches" "$out/build"
generate() {
    local name=$1 source label base rc
    shift
    {
        for source; do
            base=$source
            label=a/$source
            if [[ ! -f $source ]]; then
                base=/dev/null
                label=/dev/null
            fi
            rc=0
            diff -u --label "$label" --label "b/$source" "$base" "$out/src/$source" || rc=$?
            if [[ $rc != 1 ]]; then return 1; fi
        done
    } > "$out/patches/$name"
    patch -p1 --dry-run --fuzz=0 < "$out/patches/$name"
}
generate 01-aparat-9657.patch "$app/src/main/AndroidManifest.xml" "$java/CameraController2.java" "$java/LumiaPrecapture.java" "$test"
generate 02-hal-flash-trace.patch "$hal"
generate 03-aec-native-flash.patch "$aec"

for order in flash2-first re8-first; do
    scratch=$(mktemp -d "$out/build/$order.XXXXXX")
    base_patches=("$out"/patches/*.patch)
    re8=(camera-re8-20261203/{detail2,eiswarp,toneidx,colour3,gainstats}/patches/*.patch)
    if [[ $order == flash2-first ]]; then
        batch=("${base_patches[@]}" "${re8[@]}")
    else
        batch=("${re8[@]}" "${base_patches[@]}")
    fi
    while IFS= read -r source; do
        if [[ -f $source ]]; then
            mkdir -p "$scratch/${source%/*}"
            cp "$source" "$scratch/$source"
        fi
    done < <(awk '/^(--- a\/|\+\+\+ b\/)/ { print substr($2,3) }' "${batch[@]}" | sort -u)
    for proposal in "${batch[@]}"; do
        patch -d "$scratch" -p1 --dry-run --fuzz=0 < "$proposal"
        patch -d "$scratch" -p1 --fuzz=0 --no-backup-if-mismatch < "$proposal"
    done
    cmp "$scratch/$java/CameraController2.java" "$out/src/$java/CameraController2.java"
    cmp "$scratch/$java/LumiaPrecapture.java" "$out/src/$java/LumiaPrecapture.java"
    if [[ $order == flash2-first ]]; then
        first=$scratch
    else
        diff -qr "$first" "$scratch"
        printf '%s\n' "$scratch" > "$out/build/re8-combined-path.txt"
    fi
done
