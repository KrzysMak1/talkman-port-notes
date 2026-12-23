#!/bin/bash
# Incremental offline rebuild using the W1 release intermediates instead of a Gradle daemon.
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
A=$(cd "$D/../../../../lumia-camera-app" && pwd)
export JAVA_HOME=$PROJECT/narzedzia/jdk17
export PATH="$JAVA_HOME/bin:$A/sdk/build-tools/36.0.0:$PATH"
old=$A/build-re16-w1/opencamera/app
it=$old/build/intermediates
app=$D/build/opencamera/app
mkdir -p "$D/build/apk" "$app/build"
cd "$D/build/apk"
m=$A/gradle-home/caches/modules-2/files-2.1
cp=$(printf '%s:' "$m"/com.android.tools.build/{builder,gradle}/8.13.2/*/*.jar "$A"/gradle-home/wrapper/dists/gradle-8.13-bin/*/gradle-8.13/lib/*.jar)
android=$A/sdk/platforms/android-36/android.jar
classes=$it/javac/release/compileReleaseJavaWithJavac/classes
r=$it/compile_and_runtime_not_namespaced_r_class_jar/release/processReleaseResources/R.jar
pkg=net/sourceforge/opencamera
out=$it/project_dex_archive/release/dexBuilderRelease/out
diff -qr "$app/src" "$old/src" >diff.txt || test $? = 1
test "$(wc -l <diff.txt)" = 8
grep -F LumiaWindowsArc.java diff.txt
grep -F AndroidManifest.xml diff.txt
rm -rf classes dex
mkdir -p classes dex
exif=$(echo "$A"/gradle-home/caches/8.13/transforms/*/transformed/exifinterface-1.4.2/jars/classes.jar)
ann=$(echo "$m"/androidx.annotation/annotation-jvm/1.8.1/*/*.jar)
sources=()
names=(ImageSaver LumiaWindowsArc MyApplicationInterface cameracontroller/CameraController2 cameracontroller/ZslHistory preview/Preview lumiaui/WinSettingsActivity)
for n in "${names[@]}"; do
  sources+=("$app/src/main/java/$pkg/$n.java")
  grep -F "${n##*/}.java" diff.txt >/dev/null
done
deps=$(printf '%s:' "$A"/gradle-home/caches/8.13/transforms/*/transformed/*/jars/classes.jar "$m"/org.jetbrains.kotlin/kotlin-stdlib/1.9.0/*/*.jar "$m"/androidx.collection/collection/1.1.0/*/*.jar "$m"/androidx.lifecycle/lifecycle-common/2.6.2/*/*.jar "$m"/androidx.concurrent/concurrent-futures/1.1.0/*/*.jar "$m"/com.google.guava/listenablefuture/1.0/*/*.jar)
javac -encoding UTF-8 -source 17 -target 17 -g -proc:none --system "$A"/gradle-home/caches/8.13/transforms/*/transformed/output/jdkImage -XDstringConcat=inline -cp "$android:$classes:$r:$exif:$ann:$deps:$cp" -d classes "${sources[@]}"
find classes -name "*.class" | sort >compiled
java -cp "$cp" com.android.tools.r8.D8 --release --min-api 24 --lib "$android" --classpath "$classes" --classpath "$r" --classpath "$exif" --intermediate --file-per-class-file --output dex @compiled
find "$out" -type f | sort >inputs
for n in "${names[@]}"; do
  sed -i "\|/$pkg/$n[.$]|d" inputs
done
find dex -name '*.dex'|sort >>inputs
echo "$it/external_libs_dex/release/mergeExtDexRelease/classes.dex" >>inputs
java -cp "$cp" com.android.tools.r8.D8 --release --min-api 24 --output . @inputs
java -cp "$cp" "$D/scripts/Profile.java" "$it"/merged_art_profile/release/*/baseline-prof.txt
sed 's/versionCode="9664"/versionCode="9669"/;s/lumia.48-re16-w1/lumia.53-re16-w13/' "$it"/packaged_manifests/release/*/AndroidManifest.xml >AndroidManifest.xml
aapt2 link -I "$android" --manifest AndroidManifest.xml --stable-ids "$it"/stable_resource_ids_file/release/*/* --auto-add-overlay -o linked.apk "$A"/gradle-home/caches/8.13/transforms/*/transformed/androidx.*/*.flat "$it"/merged_res/release/*/*.flat
python3 - "$old/build/outputs/apk/release/app-release-unsigned.apk" <<'PY'
import sys,zipfile,pathlib
with zipfile.ZipFile(sys.argv[1]) as old, zipfile.ZipFile('linked.apk') as linked, zipfile.ZipFile('unaligned.apk','w') as new:
    for entry in old.infolist():
        n=entry.filename
        if n=='AndroidManifest.xml': data=linked.read(n)
        elif n in ('classes.dex','assets/dexopt/baseline.prof','assets/dexopt/baseline.profm'): data=pathlib.Path(n).name; data=pathlib.Path(data).read_bytes()
        else: data=old.read(n)
        new.writestr(entry,data)
PY
zipalign -f 4 unaligned.apk unsigned.apk
aapt2 dump badging unsigned.apk >"$D/logs/badging.txt"
grep -F "package: name='org.lineageos.lumiacamera' versionCode='9669'" "$D/logs/badging.txt"
for file in "$old"/build/outputs/apk/release/app-release-unsigned.apk unsigned.apk; do
  aapt2 dump xmltree "$file" --file AndroidManifest.xml | sed -E 's/ \(line=[0-9]+\)//g;s/9664/9669/g;s/lumia.48-re16-w1/lumia.53-re16-w13/g' >"$(basename "$file").xml"
done
diff -u app-release-unsigned.apk.xml unsigned.apk.xml
