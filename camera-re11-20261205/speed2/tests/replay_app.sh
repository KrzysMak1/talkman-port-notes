#!/usr/bin/env bash
set -euo pipefail
out=$(cd "$(dirname "$0")/.." && pwd)
cd "$out/../.."
classes="$out/build/app-replay"
mkdir -p "$classes"
jdk=$PROJECT/narzedzia/jdk17/bin
jars=(
    lumia-camera-app/sdk/platforms/android-36/android.jar
    lumia-camera-app/gradle-home/caches/8.13/transforms/*/transformed/exifinterface-1.4.2/jars/classes.jar
)
cp=$(IFS=:; echo "${jars[*]}")
export JAVA_TOOL_OPTIONS="-XX:-UsePerfData -Djava.io.tmpdir=$classes -Duser.home=$classes"
"$jdk/javac" -cp "$cp" -d "$classes" "$out/tests/jvm/"{*.java,android/*/*.java} \
    "$out/src/lumia-camera-app/opencamera/app/src/main/java/net/sourceforge/opencamera/LumiaArcJpeg.java"
"$jdk/java" -Xmx512m -XX:ActiveProcessorCount=2 -cp "$classes:$cp" \
    net.sourceforge.opencamera.ArcJpegReplay "$classes" \
    camera-parity-20261113/full-plan/hdr-framework camera-12l-20261129/smoke-v21/raw/*/*.jpg
