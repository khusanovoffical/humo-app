# Humo English — App Architecture

## 1. Core Principles
- **Single Goal:** Every feature serves measurable improvement toward IELTS Academic Band 9.
- **Small APK, On-Demand Content:** Content packs are NOT bundled in the APK. They are listed in `manifest.json` in the public GitHub content repo and downloaded as `.zip` Release assets.
- **Offline-First:** Once a pack is downloaded and SHA-256 verified, it works 100% offline. Progress is persisted locally in Drift (SQLite) and synced idempotently to the Vercel backend when online.
- **Privacy:** Voice recordings stay on the learner's device. Only written texts, scores, activity logs, and downloaded pack metadata are synced (with user consent).

## 2. Directory Structure (Feature-First)
```text
lib/
  core/
    auth/         # Telegram deep-link login, JWT/refresh, offline grace period
    config/       # Repo owner/name, backend URL, thresholds
    database/     # Drift SQLite tables & DAOs
    l10n/         # Uzbek & English strings
    router/       # go_router routes + debug gallery
    theme/        # Light/Dark glassmorphism theme tokens
    utils/        # BandEstimator, formatters
  features/
    onboarding/   # Language, consent, Telegram auth, placement test, target band
    home/         # Band overview, daily goal ring, quick skill cards
    daily_plan/   # Diagnose -> train weakest -> mock -> spaced review
    downloads/    # GitHub manifest, Range resume, SHA-256, storage manager
    vocabulary/   # SRS engine + 30 methods Gym
    reading/      # Split reader + 30 methods Gym
    listening/    # Audio player + A-B loop + 30 methods Gym
    translation/  # EN<->UZ bidirectional + 30 methods Gym
    writing/      # Task 1/2 + offline models + online AI eval + 30 methods Gym
    speaking/     # Parts 1/2/3 + local recorder + online AI eval + 30 methods Gym
    tests/        # Full timed mocks
    progress/     # Band trends, mistake journal, data-sent transparency
    profile_settings/ # Theme, language, kids skin, reduce effects/motion, sign-out
    notifications/# Local reminders & bot push handling
  shared/
    glass/        # Reusable glassmorphism components
    widgets/      # AsyncStateView, etc.
```
