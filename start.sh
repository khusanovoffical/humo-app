#!/usr/bin/env bash
# Humo English — Portable Start Script (Linux bash)
# Usage: ./start.sh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

# Keep temp files and caches on the flash drive (never pollute host /tmp or ~)
export TMPDIR="$ROOT_DIR/tmp"
export TEMP="$TMPDIR"
export TMP="$TMPDIR"
mkdir -p "$TMPDIR" "$ROOT_DIR/notes"

# Set repo-local git identity (never touches ~/.gitconfig)
if [ -d "$ROOT_DIR/.git" ]; then
  if [ -z "$(git config --local user.name || true)" ]; then
    git config --local user.name "Humo Developer"
  fi
  if [ -z "$(git config --local user.email || true)" ]; then
    git config --local user.email "dev@humoenglish.local"
  fi
  # Disable symlinks for NTFS/exFAT compatibility
  git config --local core.symlinks false
fi

# Check for unpushed commits before pulling
if git remote get-url origin >/dev/null 2>&1; then
  UNPUSHED=$(git log --branches --not --remotes --oneline 2>/dev/null || true)
  if [ -n "$UNPUSHED" ]; then
    echo "[WARNING] You have unpushed local commits:"
    echo "$UNPUSHED"
    echo ""
  fi
  echo "[INFO] Pulling latest changes from GitHub..."
  git pull --rebase || echo "[WARN] git pull failed (offline or conflict). Continuing with local copy."
else
  echo "[INFO] No 'origin' remote configured yet. Working locally."
fi

# Launch editor with user data & extensions kept on the drive
EDITOR_DATA="$ROOT_DIR/.editor-data"
EDITOR_EXT="$ROOT_DIR/.editor-extensions"
mkdir -p "$EDITOR_DATA" "$EDITOR_EXT"

if command -v antigravity >/dev/null 2>&1; then
  echo "[INFO] Opening Antigravity..."
  antigravity --user-data-dir "$EDITOR_DATA" --extensions-dir "$EDITOR_EXT" "$ROOT_DIR" || true
elif command -v code >/dev/null 2>&1; then
  echo "[INFO] Opening VS Code..."
  code --user-data-dir "$EDITOR_DATA" --extensions-dir "$EDITOR_EXT" "$ROOT_DIR" || true
else
  echo "[INFO] No GUI editor (antigravity/code) found in PATH. Edit files in: $ROOT_DIR"
fi

echo ""
echo "============================================================"
echo " REMINDER: Before removing the flash drive, run ./sync.sh"
echo "           to commit and push your changes to GitHub!"
echo "============================================================"
