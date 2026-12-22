#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
j=$PROJECT/narzedzia/jdk17/bin
mkdir -p build/history
"$j/javac" -d build/history build/opencamera/app/src/main/java/net/sourceforge/opencamera/cameracontroller/ZslHistory.java tests/HistoryTest.java
"$j/java" -ea -cp build/history net.sourceforge.opencamera.cameracontroller.HistoryTest
