#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/env.sh"

echo "========================================"
echo " Humo English USB Health Check (doctor)"
echo "========================================"

# 1. Filesystem check
FS_TYPE="$(df -T "$HUMO_ROOT" | awk 'NR==2 {print $2}')"
MOUNT_PT="$(df -T "$HUMO_ROOT" | awk 'NR==2 {print $7}')"
echo "Mount point : $MOUNT_PT"
echo "HUMO_ROOT   : $HUMO_ROOT"
echo "Filesystem  : $FS_TYPE"
if [ "$FS_TYPE" != "ext4" ]; then
  echo "  [FAIL] Filesystem MUST be ext4 (currently '$FS_TYPE')."
else
  echo "  [OK]   ext4 filesystem detected."
fi

# 2. Free space check
read -r SIZE_KB USED_KB AVAIL_KB USE_PCT <<<"$(LC_ALL=C df -Pk "$HUMO_ROOT" | awk 'NR==2 {print $2, $3, $4, $5}')"
SIZE_GB="$(LC_ALL=C awk -v k="$SIZE_KB" 'BEGIN {printf "%.2f", k/1024/1024}')"
USED_GB="$(LC_ALL=C awk -v k="$USED_KB" 'BEGIN {printf "%.2f", k/1024/1024}')"
AVAIL_GB="$(LC_ALL=C awk -v k="$AVAIL_KB" 'BEGIN {printf "%.2f", k/1024/1024}')"

echo "Disk usage  : ${USED_GB} GB used / ${SIZE_GB} GB total (${USE_PCT} used)"
echo "Free space  : ${AVAIL_GB} GB"
if [ "$AVAIL_KB" -lt 2097152 ]; then
  echo "  [CRITICAL] Less than 2 GB free! Run ./clean.sh immediately."
elif [ "$AVAIL_KB" -lt 3145728 ]; then
  echo "  [WARN] Less than 3 GB free! Run ./clean.sh (override threshold: < 3 GB)."
elif [ "$AVAIL_KB" -lt 6291456 ]; then
  echo "  [INFO] Below 6 GB target free space; monitor usage."
else
  echo "  [OK]   Healthy free space (>= 6 GB)."
fi

# 3. Portable environment paths
echo ""
echo "--- Portable SDK & Cache Paths ---"
echo "FLUTTER_ROOT      : $FLUTTER_ROOT $([ -d "$FLUTTER_ROOT" ] && echo '[OK]' || echo '[MISSING]')"
echo "ANDROID_HOME      : $ANDROID_HOME $([ -d "$ANDROID_HOME" ] && echo '[OK]' || echo '[MISSING]')"
echo "PUB_CACHE         : $PUB_CACHE $([ -d "$PUB_CACHE" ] && echo '[OK]' || echo '[MISSING]')"
echo "GRADLE_USER_HOME  : $GRADLE_USER_HOME $([ -d "$GRADLE_USER_HOME" ] && echo '[OK]' || echo '[MISSING]')"
echo "TMPDIR            : $TMPDIR $([ -d "$TMPDIR" ] && echo '[OK]' || echo '[MISSING]')"
echo "ANDROID_USER_HOME : $ANDROID_USER_HOME $([ -d "$ANDROID_USER_HOME" ] && echo '[OK]' || echo '[MISSING]')"

# 4. Toolchain checks
echo ""
echo "--- Toolchain ---"
if command -v java >/dev/null 2>&1; then
  echo "Java    : $(java -version 2>&1 | head -n 1)"
else
  echo "Java    : [MISSING] Install openjdk-17-jdk-headless on the notebook."
fi

if command -v flutter >/dev/null 2>&1; then
  echo "Flutter : $(which flutter)"
else
  echo "Flutter : [MISSING] Clone stable Flutter SDK into $FLUTTER_ROOT"
fi

if command -v adb >/dev/null 2>&1; then
  echo "adb     : $(which adb)"
  ADB_OUT="$(adb devices 2>/dev/null | awk 'NR>1 && NF>0 {printf "%s(%s) ", $1, $2}' || true)"
  echo "Devices : ${ADB_OUT:-none}"
else
  echo "adb     : [MISSING]"
fi
