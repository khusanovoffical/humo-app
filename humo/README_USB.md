# Humo English — Portable 16 GB USB Setup (Android-Only)

Everything for **Humo English** lives and runs from the 16 GB USB flash drive (`$USB/humo/`) so the Linux Mint notebook's internal disk stays clean and its 4 GB RAM is respected.

> **Target:** Android-only (`arm64-v8a`), tested on a real Android phone over USB debugging (`adb`). No Linux desktop target, no Android Studio, no emulators.

---

## 1. Space Budget Table (16 GB USB Drive, ~14.3 GiB usable)

| Component | Target Size | Notes |
| --- | --- | --- |
| Flutter SDK (`--depth 1`, `stable`) | ~2.0 GB | Only `flutter precache --android` (no web/linux/ios/windows) |
| Android SDK | ~1.3 GB | `cmdline-tools` + `platform-tools` + 1 `platforms;android-34` + 1 `build-tools;34.0.0` |
| Pub + Gradle caches | ~1.8 GB | Stored in `$USB/humo/caches/` |
| Project source + build output | ~0.8 GB | `humo_english/` + `humo_backend/`, single `arm64` APK output |
| Dev content pack | <= 0.3 GB | Keep <= 300 MB during dev; full pack only for final release |
| **Total used (development)** | **~6.2 GB** | **Target <= 8 GB** |
| **Free space reserved** | **>= 6.0 GB** | **Run `./clean.sh` whenever free space < 3 GB** |

---

## 2. Step 1 — Filesystem Check & Format to `ext4`

FAT32 and exFAT **break Flutter and Gradle** (no POSIX symlinks, no executable permissions, and a 4 GB file limit). Your drive must be formatted as **`ext4`** and plugged into a **USB 3.0** port (blue/SS port) for reasonable build speeds.

1. **Back up everything on the USB drive** to another disk before formatting.
2. Identify the USB device (verify size and `TRAN=usb`, e.g. `/dev/sda1`):
   ```bash
   lsblk -o NAME,SIZE,FSTYPE,LABEL,TRAN,MOUNTPOINTS
   ```
3. Unmount all partitions on the USB drive (replace `sdX1` with your actual partition, e.g. `sda1`):
   ```bash
   sudo umount /dev/sdX1
   ```
4. Format the partition as `ext4` with label `HUMO`:
   ```bash
   sudo mkfs.ext4 -L HUMO /dev/sdX1
   ```
   *(Optional: if your drive has an old multi-partition layout like Ventoy `sda1` + `sda2` and you want one clean 14.3 GB partition, recreate the partition table with `cfdisk /dev/sdX` or `parted` first, then run `sudo mkfs.ext4 -L HUMO /dev/sdX1`.)*
5. Remount the drive and grant write permission to your user:
   ```bash
   sudo mkdir -p /media/$USER/HUMO
   sudo mount /dev/sdX1 /media/$USER/HUMO
   sudo chown -R $USER:$USER /media/$USER/HUMO
   ```
   *(Or unplug and replug the USB drive so Linux Mint auto-mounts it at `/media/$USER/HUMO`, then run `sudo chown -R $USER:$USER /media/$USER/HUMO` once.)*

---

## 3. Portable Directory Layout

```text
/media/$USER/HUMO/humo/
  flutter/              # Flutter SDK (git clone --depth 1 -b stable)
  android-sdk/          # cmdline-tools, platform-tools, 1 platform, 1 build-tools
  caches/
    pub/                # PUB_CACHE
    gradle/             # GRADLE_USER_HOME
  tmp/                  # TMPDIR (keeps /tmp on notebook clean)
  .android/             # ANDROID_USER_HOME (avoids ~/.android)
  .editor-data/         # VS Code / Antigravity user data
  .editor-extensions/   # VS Code / Antigravity extensions
  humo_english/         # Flutter Android app
  humo_backend/         # Bot + API
  env.sh                # Exports all portable paths
  start.sh              # Checks ext4 + free space and opens editor
  clean.sh              # Cleans build/ and Gradle build caches
  doctor_usb.sh         # Prints filesystem, free space, SDK paths, warnings
  backup_usb.sh         # Copies source (not caches/SDKs) to backup dir
```

---

## 4. Notebook Packages (Minimal, Android-Only)

Do **NOT** install Linux desktop build dependencies (`clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`) or Android Studio.

Only these minimal system packages are needed on the Linux Mint notebook:

| Package | Approx. Installed Size | Purpose |
| --- | --- | --- |
| `openjdk-17-jdk-headless` | ~220 MB | Required by Gradle & `sdkmanager` |
| `git` | ~40 MB | Version control & Flutter SDK updates |
| `curl`, `unzip` | ~5 MB | Downloading `cmdline-tools` |
| `adb` (optional if using USB `platform-tools/adb`) | ~1 MB | USB debugging |

Install on Linux Mint:
```bash
sudo apt-get update
sudo apt-get install -y openjdk-17-jdk-headless git curl unzip
```

---

## 5. One-Time SDK Installation on the `ext4` USB Drive

After formatting the USB drive as `ext4` and copying the `humo/` scripts onto it:

```bash
source /media/$USER/HUMO/humo/env.sh

# 1. Install Flutter SDK (stable, shallow clone, Android artifacts only)
git clone --depth 1 -b stable https://github.com/flutter/flutter.git "$FLUTTER_ROOT"
flutter config --no-analytics
flutter config --no-enable-linux-desktop --no-enable-web --no-enable-macos-desktop --no-enable-windows-desktop
flutter precache --android

# 2. Install Android cmdline-tools (check latest URL on developer.android.com/studio#command-line-tools-only)
mkdir -p "$ANDROID_HOME/cmdline-tools"
curl -L -o "$TMPDIR/cmdline-tools.zip" \
  "https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"
unzip -q "$TMPDIR/cmdline-tools.zip" -d "$TMPDIR/cmdline-unpack"
mv "$TMPDIR/cmdline-unpack/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
rm -rf "$TMPDIR/cmdline-tools.zip" "$TMPDIR/cmdline-unpack"

# 3. Install ONLY platform-tools, ONE platform, ONE build-tools
yes | sdkmanager --licenses
sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"

# 4. Configure Gradle for 4 GB RAM & copy gradle.properties
cp "$HUMO_ROOT/gradle.properties.template" "$GRADLE_USER_HOME/gradle.properties"

# 5. Verify everything points to the USB drive
"$HUMO_ROOT/doctor_usb.sh"
flutter doctor -v
```

---

## 6. Daily Workflow: Build, Run, Clean, Backup

### Start a session
```bash
source /media/$USER/HUMO/humo/env.sh
# Or launch the editor with USB-contained data/extensions:
/media/$USER/HUMO/humo/start.sh
```

### Run on a real Android phone (USB debugging)
1. On your phone: **Settings -> Developer options -> Enable USB debugging**.
2. Connect via USB cable, accept the RSA prompt on the phone, and verify:
   ```bash
   adb devices
   ```
3. Run the app:
   ```bash
   source /media/$USER/HUMO/humo/env.sh
   cd "$HUMO_ROOT/humo_english"
   flutter run
   ```

### Build final `arm64-v8a` release APK
```bash
source /media/$USER/HUMO/humo/env.sh
cd "$HUMO_ROOT/humo_english"
flutter build apk --release --target-platform android-arm64
```
Install directly to the connected phone (do not keep multiple APK copies on the USB drive):
```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

### Clean caches when free space < 3 GB
```bash
/media/$USER/HUMO/humo/clean.sh
```

### Backup source & eject cleanly
Flash drives can fail unexpectedly. Initialize a git repo inside `humo_english/` and `humo_backend/`, commit often, and back up source to a second location:
```bash
/media/$USER/HUMO/humo/backup_usb.sh /path/to/second/location/humo_backup
```
Always eject cleanly before unplugging:
```bash
sync
udisksctl unmount -b /dev/sdX1
```
