# Humo English — Project Handover

**Goal:** Raise learners to **IELTS Academic Band 9** in Reading, Listening, Writing, and Speaking (supported by Vocabulary and Translation), with an Uzbek & English interface.

---

## 1. What Exists in This Workspace

- **`RULES.md` & `STATUS.md`**: Workspace rules and complete 0–13 stage tracker.
- **Workflow & CI/CD (`.github/workflows/`, `start.*`, `sync.*`, `README_WORKFLOW.md`)**:
  - Cross-OS launch & sync scripts for Windows 10 (PowerShell) and Linux Mint (bash).
  - GitHub Actions for Flutter CI (`app-ci.yml`), signed `arm64-v8a` APK release (`app-release.yml`), Backend CI (`backend-ci.yml`), and Content validation (`content-validate.yml`).
- **Flutter Android App (`humo_english/`)**:
  - Glassmorphic Light/Dark design system (`lib/core/theme/`, `lib/shared/glass/`), 21 original SVG icons (`assets/icons/`), Humo bird SVG logos (`assets/logo/`), and hidden `/debug/gallery` route.
  - Resumable, SHA-256 verified Download Manager (`lib/features/downloads/`) with HTTP Range support and per-method pack downloads.
  - All 6 skill modules with **30 methods each** (180 methods total) in their Gym screens: Vocabulary (FSRS/SM-2 + 90-day simulation), Reading (14 Academic question types + locate-in-text), Listening (A-B loop, speed, exam mode), Translation (EN<->UZ, 9 modes), Writing (Task 1/2 + AI eval contract), Speaking (Parts 1/2/3 + local-only recordings).
  - Daily Improvement Engine (`DailyPlanEngine`), local reminders with quiet hours, and "Data Sent & Privacy" transparency screen.
- **Telegram Bot & Vercel Backend (`humo_backend/`)**:
  - TypeScript + `grammY` webhook + Vercel Functions + Neon Postgres schema (`migrations/001_init.sql`).
  - JWT auth, idempotent `/v1/sync` (rejects voice payloads), AI evaluation endpoints, and **30 Telegram Admin Panel functions**.
- **Content Pipeline (`humo_content/`)**:
  - JSON schemas, `tools/build_packs.py` (zips + SHA-256 + `manifest.json`), `tools/validate_content.py` (`QA_REPORT.md`), and 186 validated starter packs.

---

## 2. How to Run & Test

### Windows 10 (PowerShell)
```powershell
.\start.ps1
cd humo_backend; npm test
python3 humo_content\tools\validate_content.py
.\sync.ps1 "chore: update"
```

### Linux (bash)
```bash
./start.sh
cd humo_backend && npm test
python3 humo_content/tools/validate_content.py
./sync.sh "chore: update"
```

### Building the Signed Release APK (Cloud via GitHub Actions)
1. Push a tag (e.g. `git tag v1.0.0 && git push origin v1.0.0`) or run **Build Release APK** manually in GitHub Actions.
2. Download `app-arm64-v8a-release.apk` from the workflow artifact or GitHub Release and install on your Android phone.

---

## 3. Accounts & Tokens You Must Create

1. **GitHub Repositories:**
   - **Private repo** for `humo_english/` + `humo_backend/` + `.github/`
   - **Public repo** for `humo_content/` (update `AppConfig.contentRepoOwner` / `contentRepoName` in `humo_english/lib/core/config/app_config.dart` to match)
   - **Private repo** for nightly DB backups (`GITHUB_BACKUP_REPO`)
2. **GitHub Actions Secrets** (in the private app repo):
   - `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEY_ALIAS`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD`
3. **Telegram Bot (`@BotFather`):**
   - Run `/newbot` -> copy `TELEGRAM_BOT_TOKEN` and your numeric Telegram ID (`ADMIN_TELEGRAM_IDS`).
4. **Neon Postgres (`neon.tech`):**
   - Create a free project, run `humo_backend/migrations/001_init.sql`, and copy `DATABASE_URL`.
5. **Vercel (`vercel.com`):**
   - Deploy `humo_backend/`, set all variables from `humo_backend/.env.example` (including `AI_API_KEY` and `GITHUB_CONTENT_TOKEN`), then call Telegram `setWebhook` (see `humo_backend/README.md`).

---

## 4. Honest Limitations

- **Flutter CLI not installed on this build host:** `humo_backend` (`npm test`: 4/4 passed) and `humo_content` (`validate_content.py`: 186/186 packs passed) were executed and verified locally, whereas `flutter analyze`, `flutter test`, and `flutter build apk` were not run locally and are configured to run on GitHub Actions (`app-ci.yml` / `app-release.yml`).
- **Launch Content Volume:** `humo_content/` includes 186 validated starter packs (6 core + 180 method packs) and the full automated packer (`build_packs.py`). Expanding to the full target volume (120 Reading passages, 80 Opus audio tracks, 3,000+ Vocabulary entries, etc.) is done by dropping JSON/audio files into `humo_content/content/` and running `build_packs.py`.
- **Database & AI Wiring:** `humo_backend/api/` endpoints define the full contracts, auth, and idempotency logic; wire `@neondatabase/serverless` queries and your `AI_API_KEY` provider call in `api/v1/writing/evaluate.ts` and `api/v1/speaking/evaluate.ts` before production launch.
