#!/usr/bin/env bash
set -euo pipefail

# Backs up source code (NOT SDKs, caches, or build outputs) to a second location.
# Usage: ./backup_usb.sh /path/to/backup_dir

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DEST="${1:-${HUMO_BACKUP_DIR:-}}"

if [ -z "$BACKUP_DEST" ]; then
  echo "Usage: $0 <backup-destination-directory>"
  echo "Example: $0 /media/\$USER/BACKUP_DRIVE/humo_backup"
  exit 1
fi

mkdir -p "$BACKUP_DEST"

echo "Backing up Humo source & scripts from $SCRIPT_DIR to $BACKUP_DEST ..."
rsync -av --delete \
  --exclude 'flutter/' \
  --exclude 'android-sdk/' \
  --exclude 'caches/' \
  --exclude 'tmp/' \
  --exclude '.android/' \
  --exclude '.editor-data/' \
  --exclude '.editor-extensions/' \
  --exclude '*/build/' \
  --exclude '*/.dart_tool/' \
  --exclude '*/.gradle/' \
  --exclude '*.apk' \
  "$SCRIPT_DIR/" "$BACKUP_DEST/"

sync
echo "Backup complete."
