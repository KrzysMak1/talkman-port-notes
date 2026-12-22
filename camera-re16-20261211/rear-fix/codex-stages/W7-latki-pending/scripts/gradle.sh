#!/bin/bash
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
A=$(cd "$D/../../../../lumia-camera-app" && pwd)
export JAVA_HOME=$PROJECT/narzedzia/jdk17 GRADLE_USER_HOME=$A/gradle-home ANDROID_USER_HOME=$A/android-user-home
export PATH="$JAVA_HOME/bin:$PATH" JAVA_TOOL_OPTIONS="-Duser.language=en -Duser.country=US -Djava.io.tmpdir=$D/build/tmp -XX:-UsePerfData"
cd "$D/build/opencamera"
./gradlew --offline --no-daemon :app:assembleRelease
