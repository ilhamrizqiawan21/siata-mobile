#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/dev-env.sh"
java -version
flutter --version
android --sdk="$ANDROID_HOME" sdk install platform-tools
android --sdk="$ANDROID_HOME" sdk install platforms/android-36
android --sdk="$ANDROID_HOME" sdk install build-tools/36.0.0
android --sdk="$ANDROID_HOME" sdk install ndk/28.2.13676358
android --sdk="$ANDROID_HOME" sdk install emulator
android --sdk="$ANDROID_HOME" sdk install system-images/android-36/google_apis/x86_64
flutter doctor -v
bash "$SIATA_PROJECT_ROOT/scripts/check-dev.sh"
