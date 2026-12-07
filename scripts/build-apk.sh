#!/usr/bin/env bash
# Build release APK, lalu salin ke dist/siata-mobile-<versi>.apk
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/dev-env.sh"
cd "$SIATA_PROJECT_ROOT/siata_mobile"
version="$(sed -n 's/^version: *\([^+]*\).*/\1/p' pubspec.yaml)"
flutter build apk --release "$@"
mkdir -p "$SIATA_PROJECT_ROOT/dist"
out="$SIATA_PROJECT_ROOT/dist/siata-mobile-$version.apk"
cp build/app/outputs/flutter-apk/app-release.apk "$out"
echo "APK: $out"
