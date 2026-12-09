#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/env.sh"

echo "=== Humo English Portable Launcher ==="

# 1. Check filesystem (must be ext4)
FS_TYPE="$(df -T "$HUMO_ROOT" | awk 'NR==2 {print $2}')"
if [ "$FS_TYPE" != "ext4" ]; then
  echo "ERROR: Drive filesystem is '$FS_TYPE', not 'ext4'."
  echo "Flutter/Gradle require ext4 (symlinks, permissions, >4GB support)."
  echo "See $HUMO_ROOT/README_USB.md for backup & mkfs.ext4 instructions."
  exit 1
fi

# 2. Check free space (warn below 3 GB, critical below 2 GB)
AVAIL_KB="$(df -Pk "$HUMO_ROOT" | awk 'NR==2 {print $4}')"
AVAIL_GB="$(awk -v kb="$AVAIL_KB" 'BEGIN {printf "%.2f", kb/1024/1024}')"
echo "Drive: $HUMO_ROOT ($FS_TYPE) | Free: ${AVAIL_GB} GB"

if [ "$AVAIL_KB" -lt 2097152 ]; then
  echo "CRITICAL: Less than 2 GB free! Running clean.sh is strongly recommended."
elif [ "$AVAIL_KB" -lt 3145728 ]; then
  echo "WARNING: Less than 3 GB free. Consider running: $HUMO_ROOT/clean.sh"
fi

# 3. Determine project directory to open
TARGET_DIR="$HUMO_ROOT"
if [ -d "$HUMO_ROOT/humo_english" ]; then
  TARGET_DIR="$HUMO_ROOT/humo_english"
fi

# 4. Open editor with user-data & extensions stored on USB
EDITOR_DATA="$HUMO_ROOT/.editor-data"
EDITOR_EXT="$HUMO_ROOT/.editor-extensions"
mkdir -p "$EDITOR_DATA" "$EDITOR_EXT"

if command -v antigravity >/dev/null 2>&1; then
  echo "Opening $TARGET_DIR in Antigravity..."
  nohup antigravity --user-data-dir "$EDITOR_DATA" --extensions-dir "$EDITOR_EXT" "$TARGET_DIR" >/dev/null 2>&1 &
elif command -v code >/dev/null 2>&1; then
  echo "Opening $TARGET_DIR in VS Code..."
  nohup code --user-data-dir "$EDITOR_DATA" --extensions-dir "$EDITOR_EXT" "$TARGET_DIR" >/dev/null 2>&1 &
else
  echo "No GUI editor (antigravity/code) found in PATH."
  echo "Environment is loaded in this shell if you run: source \"$HUMO_ROOT/env.sh\""
fi
