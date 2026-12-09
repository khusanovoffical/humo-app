# Humo English — Workspace Rules

The workspace folder lives on a removable flash drive (`<DRIVE>/humo/` or workspace root) and is opened on different computers: a Linux Mint notebook and Windows 10 school computers.

1. **Workspace-only writes:** Create and edit files ONLY inside this workspace folder. Never write project files, caches, build outputs, downloads, or logs to the computer's home/user folders or system folders.
2. **No system-wide installs or admin rights:** Do not install software system-wide, and do not ask for admin rights. If a tool is missing, state which one and give two options: use the cloud build (GitHub Actions) or a portable version placed inside this workspace under `tools/`.
3. **OS-neutral, relative paths:** Keep paths relative and OS-neutral. Every command proposed must be given for both Windows (PowerShell) and Linux (bash). Never hard-code a drive letter or mount path.
4. **Keep the workspace small & clean:** Large files (SDKs, caches, build outputs, APKs) must not be committed and should stay under `tools/` or `build/`, which are git-ignored. Keep the whole workspace small (target under 1 GB without tools).
5. **No secrets in files:** Never store passwords or tokens in files. Enter them in the browser/credential prompt when needed.
6. **End-of-task checklist:** At the end of every task: list changed files, run analysis/tests if the tool exists, and remind the owner to run the sync script (`git add`/`commit`/`push`) before removing the flash drive.
7. **Single product goal:** The only goal of this product is raising the learner to IELTS Academic band 9 in Reading, Listening, Writing, and Speaking. Do not add unrelated features.
