#!/usr/bin/env bash
set -euo pipefail
tests=$(cd "$(dirname "$0")" && pwd)
cd "$tests/../../.."
tree=$1
output=$2
mkdir -p "$output"
app=lumia-camera-app/opencamera/app
pkg=$app/src/main/java/net/sourceforge/opencamera
build=camera-re11-20261205/speed2/build/app.oitXqM/$app/build/intermediates
classes=$build/javac/release/compileReleaseJavaWithJavac/classes
r_dir=$build/compile_and_runtime_not_namespaced_r_class_jar/release/processReleaseResources/R.jar
jvm=camera-re11-20261205/speed2/tests/jvm
jdk=$PROJECT/narzedzia/jdk17/bin
jars=(
    lumia-camera-app/sdk/platforms/android-36/android.jar
    lumia-camera-app/gradle-home/caches/8.13/transforms/*/transformed/exifinterface-1.4.2/jars/classes.jar
)
cp=$(IFS=:; echo "${jars[*]}")
fullcp="$cp:$classes:$r_dir"
while IFS= read -r jar; do fullcp="$fullcp:$jar"; done < <(
    rg --files --hidden --no-ignore lumia-camera-app/gradle-home/caches -g 'classes.jar' \
        -g 'annotation-jvm-1.8.1.jar' -g 'kotlin-stdlib-1.9.0.jar' -g 'collection-1.1.0.jar' \
        -g 'concurrent-futures-1.1.0.jar' -g 'listenablefuture-1.0.jar' -g 'lifecycle-common-2.6.2.jar')
export JAVA_TOOL_OPTIONS="-XX:-UsePerfData -Djava.io.tmpdir=$output -Duser.home=$output"
"$jdk/javac" -cp "$fullcp" -d "$output" "$tree/$pkg/"{LumiaArcFlash,LumiaArcJpeg,LumiaWindowsArc,cameracontroller/CameraController2,preview/Preview}.java
printf 'PASS javac changed Aparat 9658 sources\n'
"$jdk/javac" -cp "$output:$fullcp" -d "$output" "$tests/FlashReplay.java" "$jvm"/android/*/*.java
input=(camera-12l-20261129/measure-v22/A-pdafall0/raw/smoke_rear_flash_on/*.jpg)
"$jdk/java" -Djava.awt.headless=true -cp "$output:$cp" net.sourceforge.opencamera.FlashReplay "${input[0]}" "$output"
python - "$output" <<'PY'
from pathlib import Path
import sys
from PIL import Image

root = Path(sys.argv[1])
for index, flash in enumerate((25, 25, 25, 24, 16, 16, 16)):
    with Image.open(root / f"flash-{index}.jpg") as image:
        assert image.getexif().get_ifd(0x8769)[0x9209] == flash
print("PASS independent Pillow EXIF 0x9209 readback on seven files")
PY
