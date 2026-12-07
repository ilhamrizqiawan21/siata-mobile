#!/usr/bin/env bash
set -euo pipefail
project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -x "$project_root/.tooling/flutter/bin/flutter" ]]; then
  source "$project_root/scripts/dev-env.sh"
fi
cd "$project_root/siata_mobile"
if ! command -v flutter >/dev/null 2>&1; then
  echo 'BLOCKED: Flutter tidak ditemukan di PATH. Siapkan SDK sesuai README.md.' >&2
  exit 1
fi
flutter --version
flutter doctor -v
flutter pub get
# Check formatting without modifying the working tree.
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --concurrency="${TEST_CONCURRENCY:-4}"
