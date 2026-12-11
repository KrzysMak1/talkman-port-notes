#!/usr/bin/env bash
set -euo pipefail
out=$(cd "$(dirname "$0")/.." && pwd)
cd "$out/../.."
work=$PWD
app=lumia-camera-app/opencamera/app
pkg=net/sourceforge/opencamera/cameracontroller
mkdir -p "$out/build"
unit="$(mktemp -d "$out/build/app.XXXXXX")/lumia-camera-app"
mkdir -p "$unit"
intermediates="$unit/opencamera/app/build/intermediates"
javac_dir=javac/release/compileReleaseJavaWithJavac/classes
r_dir=compile_and_runtime_not_namespaced_r_class_jar
classes="$intermediates/$javac_dir"
mkdir -p "$classes" "$unit/opencamera/app/src/test/java/$pkg" "$out/build/javatmp"
for n in sdk gradle-home; do ln -sfn "$work/lumia-camera-app/$n" "$unit/$n"; done
ln -sfn "$work/$app/build/intermediates/$r_dir" "$intermediates/$r_dir"
main="$unit/opencamera/app/src/main"
if [[ -L $main ]]; then unlink "$main"; fi
mkdir -p "$main"
cp -a "$app/src/main/." "$main/"
cp -a "$app/src/test/." "$unit/opencamera/app/src/test/"
flash="$work/camera-re9-20261204/flash2/patches/01-aparat-9657.patch"
patch -d "$unit/.." -p1 --fuzz=0 <"$flash"
# Preserve both feature sets. The speed patch is also directly applicable to v21.
sed -e 's/^-    android:versionCode="9656"/-    android:versionCode="9657"/' \
    -e 's/^-    android:versionName="1.56.2-lumia.40"/-    android:versionName="1.56.2-lumia.41"/'     "$out/patches/01-aparat-9658-arcfast2.patch" | patch -d "$unit/.." -p1 --fuzz=0
export JAVA_TOOL_OPTIONS="-XX:-UsePerfData -Djava.io.tmpdir=$out/build/javatmp -Duser.home=$out/build/javatmp"
classpath="$classes:$intermediates/$r_dir/release/processReleaseResources/R.jar:lumia-camera-app/sdk/platforms/android-36/android.jar"
while IFS= read -r jar; do classpath="$classpath:$jar"; done < <(
    rg --files --hidden --no-ignore lumia-camera-app/gradle-home/caches -g 'classes.jar' \
        -g 'annotation-jvm-1.8.1.jar' -g 'kotlin-stdlib-1.9.0.jar' -g 'collection-1.1.0.jar' \
        -g 'concurrent-futures-1.1.0.jar' -g 'listenablefuture-1.0.jar' -g 'lifecycle-common-2.6.2.jar')
mapfile -t sources < <(rg --files "$main/java" -g '*.java' | sort)
$PROJECT/narzedzia/jdk17/bin/javac -encoding UTF-8 -source 17 -target 17 \
    -cp "$classpath" -d "$classes" "${sources[@]}"
cd "$unit/opencamera/app"
python3 -B "$work/lumia-camera-app/run_unit_tests.py" "$unit"
