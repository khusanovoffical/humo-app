# Humo English (Flutter Android App)

**Goal:** Raise learners to **IELTS Academic Band 9** in Reading, Listening, Writing, and Speaking (supported by Vocabulary and Translation), with an Uzbek & English interface.

---

## Setup & Commands (OS-Neutral)

### Windows 10 (PowerShell)
```powershell
cd humo_english
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi --target-platform android-arm64
```

### Linux (bash)
```bash
cd humo_english
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi --target-platform android-arm64
```

> **Note:** On school PCs without Flutter installed, push to GitHub and let `.github/workflows/app-ci.yml` and `.github/workflows/app-release.yml` run analysis, tests, and APK builds in the cloud.
