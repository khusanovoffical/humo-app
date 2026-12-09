# Humo English — Development Workflow (Notebook + School PC + Flash Drive)

**Principle:** GitHub is the home of the project; the flash drive is only a bag.

- **Source code** (`humo_english/` + `humo_backend/`) lives in a **private** GitHub repository.
- **Content** (`humo_content/`) lives in a **public** GitHub repository (with `manifest.json` + Release zip packs).
- **Builds, tests, and static analysis** run in **GitHub Actions** (cloud), so school computers need **no SDKs, no caches, and no admin rights**.

---

## 1. Flash Drive Setup (16 GB, NTFS or exFAT)

Format the flash drive as **exFAT** (or **NTFS**) so it works seamlessly on both **Windows 10** and **Linux Mint** (formatting erases the drive).

Directory layout on `<DRIVE>/humo/`:
```text
<DRIVE>/humo/
  humo_english/       # Flutter Android app
  humo_backend/       # Vercel serverless API + Telegram bot
  humo_content/       # Public content repo (schemas, tools, packs)
  notes/              # Personal notes
  start.ps1           # Windows launcher
  start.sh            # Linux launcher
  sync.ps1            # Windows commit + push
  sync.sh             # Linux commit + push
  RULES.md            # Workspace rules
  STATUS.md           # Stage tracker
```

---

## 2. School Computer Checklist

### Windows 10 (PowerShell)
1. Plug in the flash drive and open PowerShell in `<DRIVE>\humo\`:
   ```powershell
   .\start.ps1
   ```
2. Edit code with Antigravity / VS Code (user data stays on the drive).
3. Commit and push before unplugging (refuses to run without internet):
   ```powershell
   .\sync.ps1 "feat: describe your change"
   ```
4. Check GitHub Actions in your browser — when green, download the `app-arm64-v8a-release.apk` artifact and install on your phone.
5. **Clear cached GitHub credentials** before leaving a shared school PC:
   ```powershell
   cmdkey /list | Select-String "git:"
   cmdkey /delete:git:https://github.com
   ```

### Linux Mint (bash)
1. Plug in the flash drive and open a terminal in `/media/$USER/<LABEL>/humo/`:
   ```bash
   chmod +x start.sh sync.sh
   ./start.sh
   ```
2. Edit code with Antigravity / VS Code.
3. Commit and push before unplugging:
   ```bash
   ./sync.sh "feat: describe your change"
   ```
4. Clear cached credentials if any were stored:
   ```bash
   git credential-cache exit
   rm -f ~/.git-credentials
   ```

---

## 3. Notebook (4 GB RAM) Lightweight Settings

When building locally on your Linux Mint notebook:
- **No Android emulator** — test on a real Android phone via USB debugging (`adb devices`).
- **Limit Gradle memory** in `humo_english/android/gradle.properties`:
  ```properties
  org.gradle.jvmargs=-Xmx1536m -XX:MaxMetaspaceSize=512m -Dfile.encoding=UTF-8
  org.gradle.daemon=false
  ```
- Close browser tabs/heavy apps during local builds, or push to GitHub and let **GitHub Actions** build the APK in the cloud.

---

## 4. Tokens & Secrets Policy

- **NEVER** store tokens, passwords, or `.jks` keystores in files on the flash drive.
- Use GitHub's browser login / credential prompt on each session.
- Production secrets live only in:
  - **GitHub Repository Secrets:** `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEY_ALIAS`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD`
  - **Vercel Environment Variables:** `TELEGRAM_BOT_TOKEN`, `DATABASE_URL`, `JWT_SECRET`, `GITHUB_CONTENT_TOKEN`, `AI_API_KEY`, `ADMIN_TELEGRAM_IDS`

---

## 5. Honest List: What the Editor / OS May Leave on a School PC

Even with `--user-data-dir` and `TMPDIR` pointed at the flash drive:
1. **Windows Explorer / Linux Recent Files:** OS-level recently opened folder/file history.
2. **Browser session / cookies:** If you sign in to GitHub in Chrome/Edge, sign out or use an **Incognito/Private** window.
3. **Windows Credential Manager:** Git for Windows (`GCM`) may cache your GitHub OAuth token unless cleared with `cmdkey /delete:git:https://github.com`.
4. **GPU / font shader caches:** Minor Chromium/Electron shader caches in `%LOCALAPPDATA%` on Windows if not using portable mode.
