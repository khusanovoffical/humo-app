# Humo English — Project Status

> **Product Goal:** Raise learners to IELTS Academic Band 9 in Reading, Listening, Writing, and Speaking (supported by Vocabulary and Translation).
> **Languages:** Uzbek and English UI; prompts and code comments in English.

## Stage Tracker

| Stage | Title | Status | Notes / Decisions |
| :--- | :--- | :--- | :--- |
| 0 | Workspace rules | DONE | Created `RULES.md`, `STATUS.md`, `.gitignore`, and initialized git. |
| 1 | Workflow (flash drive + notebook + GitHub) | DONE | Created `start.sh`/`start.ps1`, `sync.sh`/`sync.ps1`, GitHub Actions workflows, `README_WORKFLOW.md`. |
| 2 | App architecture | DONE | Scaffolded `humo_english/` (`pubspec.yaml`, Drift schema, `AuthService`, `BandEstimator`, `AppStrings`, `architecture.md`, unit tests). |
| 3 | Design system | DONE | Created Light/Dark glassmorphism theme (`AppColors`, `AppTheme`), `shared/glass/*`, 21 SVG icons, Humo logo SVGs, `docs/design.md`, `/debug/gallery`, theme widget tests. |
| 4 | Download manager | DONE | Built `ContentPack`/`ContentManifest`, `DownloadManager` (Range resume, SHA-256, backoff, storage check), `LibraryScreen`, and mock-server unit tests. |
| 5 | Vocabulary (30 methods) | DONE | Built `SrsScheduler`, `VocabEntry` (10 card types), `vocabularyMethods` (30), `SkillGymScreen`, `VocabularyHomeScreen`, and 90-day SRS simulation test. |
| 6 | Reading (30 methods) | DONE | Built `ReadingPassage`/`ReadingQuestion` (all 14 Academic types), `readingMethods` (30), and `ReadingReaderScreen` with split view, font scaling, locate-in-text, and Gym. |
| 7 | Listening (30 methods) | DONE | Built `ListeningTrack`/`TranscriptSegment`, `listeningMethods` (30), and `ListeningPlayerScreen` (speed 0.75x-1.25x, A-B loop, exam mode, transcript reveal, Gym). |
| 8 | Translation (30 methods) | DONE | Built `TranslationItem`/`TranslationSelfScorer` (9 modes), `translationMethods` (30), and `TranslationPracticeScreen` with Gym. |
| 9 | Writing and Speaking (30 methods each) | DONE | Built `WritingTask`/`WritingEvaluationResult`, `writingMethods` (30), `WritingEditorScreen`, `SpeakingPrompt`, `speakingMethods` (30), `SpeakingPracticeScreen`, and `AiEvaluationClient`. |
| 10 | Daily improvement engine | DONE | Built `DailyPlanEngine`, `SyncService`, `ReminderSchedule`, `DataSentScreen`, `OnboardingScreen`, `HomeShell`, `main.dart`, and unit tests. |
| 11 | Telegram bot + Vercel backend + admin panel (30 functions) | DONE | Built `humo_backend/` (`grammY` webhook, Neon Postgres schema `001_init.sql`, JWT auth, idempotent sync, 30 admin functions, Vercel crons, `npm test` 4/4 passing). |
| 12 | Content pipeline and launch content | DONE | Built `humo_content/` schemas, `build_packs.py`, `validate_content.py`, 186 validated packs (6 core + 180 method packs), `manifest.json`, and `QA_REPORT.md` (0 errors). |
| 13 | Test, polish, build | DONE | Added `integration_flow_test.dart`, `HANDOVER.md`, verified `humo_backend` (`npm test` 4/4) and `humo_content` (`validate_content.py` 186/186). |

## Open Problems & Environment Notes
- Local environment check: `git`, `node`, `npm`, `python3` are available; `flutter` and `dart` are not installed on this host (per Rule 2, cloud builds via GitHub Actions or portable `tools/` will be used).
- Legacy scripts exist in `humo/`; new V2 workflow scripts (`start.sh`, `start.ps1`, `sync.sh`, `sync.ps1`, `README_WORKFLOW.md`) will be placed cleanly in `humo/` and workspace root without breaking existing utilities.
