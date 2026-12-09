#!/usr/bin/env bash
# Portable environment setup for Humo English (Android-only, 16 GB USB ext4)
# Usage: source /media/<user>/<LABEL>/humo/env.sh

# Resolve HUMO_ROOT from this script's location (works regardless of mount label)
if [ -n "${BASH_SOURCE[0]:-}" ]; then
  _ENV_SCRIPT="${BASH_SOURCE[0]}"
elif [ -n "${ZSH_VERSION:-}" ]; then
  _ENV_SCRIPT="${(%):-%x}"
else
  _ENV_SCRIPT="$0"
fi

export HUMO_ROOT="$(cd "$(dirname "$_ENV_SCRIPT")" && pwd)"
export USB_MOUNT="$(dirname "$HUMO_ROOT")"

# SDK & Tooling paths on USB
export FLUTTER_ROOT="$HUMO_ROOT/flutter"
export ANDROID_HOME="$HUMO_ROOT/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"

# Caches, temp, and user config on USB (keep notebook internal disk clean)
export PUB_CACHE="$HUMO_ROOT/caches/pub"
export GRADLE_USER_HOME="$HUMO_ROOT/caches/gradle"
export TMPDIR="$HUMO_ROOT/tmp"
export TEMP="$TMPDIR"
export TMP="$TMPDIR"
export ANDROID_USER_HOME="$HUMO_ROOT/.android"

# Keep 4 GB RAM notebook stable during Gradle builds
export GRADLE_OPTS="-Dorg.gradle.jvmargs=-Xmx1536m -Dorg.gradle.daemon=false -Dorg.gradle.vfs.watch=false"

# Ensure required directories exist
mkdir -p \
  "$PUB_CACHE" \
  "$GRADLE_USER_HOME" \
  "$TMPDIR" \
  "$ANDROID_USER_HOME" \
  "$HUMO_ROOT/caches"

# Prepend USB SDK binaries to PATH (avoid duplicates on re-source)
_add_path() {
  case ":$PATH:" in
    *":$1:"*) ;;
    *) export PATH="$1:$PATH" ;;
  esac
}

_add_path "$ANDROID_HOME/platform-tools"
_add_path "$ANDROID_HOME/cmdline-tools/latest/bin"
_add_path "$FLUTTER_ROOT/bin"

unset _ENV_SCRIPT
unset -f _add_path
