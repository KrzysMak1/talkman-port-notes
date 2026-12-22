#!/bin/bash
set -eu
cd "$(dirname "$0")"
exec flock $WORK/.android-build.lock bash worker.sh
