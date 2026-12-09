#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/env.sh"

BEFORE_KB="$(df -Pk "$HUMO_ROOT" | awk 'NR==2 {print $4}')"
BEFORE_GB="$(awk -v kb="$BEFORE_KB" 'BEGIN {printf "%.2f", kb/1024/1024}')"
echo "Free space before clean: ${BEFORE_GB} GB"

# 1. Flutter clean in humo_english (if Flutter & project exist)
if [ -d "$HUMO_ROOT/humo_english" ]; then
  echo "Cleaning humo_english build artifacts..."
  if command -v flutter >/dev/null 2>&1; then
    (cd "$HUMO_ROOT/humo_english" && flutter clean) || true
  fi
  rm -rf "$HUMO_ROOT/humo_english/build" \
         "$HUMO_ROOT/humo_english/.dart_tool" \
         "$HUMO_ROOT/humo_english/android/.gradle"
fi

# 2. Clear Gradle build caches & daemon logs (keeps downloaded dependencies if space allows,
#    or clears build-cache-* which grow largest)
if [ -d "$GRADLE_USER_HOME" ]; then
  echo "Cleaning Gradle build caches and daemon files..."
  rm -rf "$GRADLE_USER_HOME/caches/build-cache-"* \
         "$GRADLE_USER_HOME/daemon" \
         "$GRADLE_USER_HOME/.tmp"
fi

# 3. Clear USB TMPDIR
if [ -d "$TMPDIR" ]; then
  echo "Cleaning USB temp directory ($TMPDIR)..."
  rm -rf "${TMPDIR:?}/"*
fi

# 4. If still < 3 GB free, also clear Gradle downloaded transforms/modules cache
AFTER_KB="$(df -Pk "$HUMO_ROOT" | awk 'NR==2 {print $4}')"
if [ "$AFTER_KB" -lt 3145728 ]; then
  echo "Free space still below 3 GB; clearing Gradle wrapper/transforms caches..."
  rm -rf "$GRADLE_USER_HOME/caches/transforms-"* \
         "$GRADLE_USER_HOME/caches/modules-2/files-2.1"/*/.tmp 2>/dev/null || true
fi

FINAL_KB="$(df -Pk "$HUMO_ROOT" | awk 'NR==2 {print $4}')"
FINAL_GB="$(awk -v kb="$FINAL_KB" 'BEGIN {printf "%.2f", kb/1024/1024}')"
FREED_MB="$(awk -v a="$FINAL_KB" -v b="$BEFORE_KB" 'BEGIN {printf "%.1f", (a-b)/1024}')"
echo "Free space after clean: ${FINAL_GB} GB (freed ${FREED_MB} MB)"
