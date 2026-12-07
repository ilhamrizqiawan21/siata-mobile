# Source this file from bash: source scripts/dev-env.sh
SIATA_PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$SIATA_PROJECT_ROOT/.tooling/flutter/bin:$PATH"
export PUB_CACHE="$SIATA_PROJECT_ROOT/.tooling/pub-cache"
export JAVA_HOME="$SIATA_PROJECT_ROOT/.tooling/jdk"
export ANDROID_HOME="$SIATA_PROJECT_ROOT/.tooling/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export GRADLE_USER_HOME="$SIATA_PROJECT_ROOT/.tooling/gradle"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
export XDG_CONFIG_HOME="$SIATA_PROJECT_ROOT/.tooling/config"
export ANDROID_USER_HOME="$SIATA_PROJECT_ROOT/.tooling/android-user"
export ANDROID_AVD_HOME="$SIATA_PROJECT_ROOT/.tooling/avd"
export PATH="$ANDROID_HOME/emulator:$PATH"
export DASH__SUPPRESS_ANALYTICS=true
export JAVA_TOOL_OPTIONS="-Djava.util.prefs.userRoot=$SIATA_PROJECT_ROOT/.tooling/java-prefs"
export FLUTTER_SUPPRESS_ANALYTICS=true
export ANALYZER_STATE_LOCATION_OVERRIDE="$SIATA_PROJECT_ROOT/.tooling/dart-server"
export ANDROID_EMULATOR_HOME="$ANDROID_USER_HOME"
export ADB_VENDOR_KEYS="$ANDROID_USER_HOME/adbkey"
