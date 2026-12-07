#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/dev-env.sh"
if [[ ! -r /dev/kvm || ! -w /dev/kvm ]]; then
  echo 'KVM tidak bisa diakses. Jalankan skrip ini dari terminal host biasa, di luar sandbox.' >&2
  exit 1
fi
export XDG_RUNTIME_DIR="$SIATA_PROJECT_ROOT/.tooling/runtime"
export QT_QPA_PLATFORM=xcb
mkdir -p "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"
if [[ ! -f "$ANDROID_AVD_HOME/siata_pixel.ini" ]]; then
  printf 'no\n' | avdmanager create avd --name siata_pixel --package 'system-images;android-36;google_apis;x86_64' --device pixel_7 --path "$ANDROID_AVD_HOME/siata_pixel.avd"
fi
exec emulator -avd siata_pixel -accel on -gpu swiftshader -feature -Vulkan -no-audio -no-snapshot -no-metrics -cores 2 -skin 720x1280 -dpi-device 280 "$@"
