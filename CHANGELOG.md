# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [6fb9949] - 2026-12-26 09:53:47 IST

- **Progression**: `0ba6f15` --> `6fb9949`
- **Old Commit Hash**: `0ba6f15`
- **New Commit Hash**: `6fb9949`
- **Timestamp (IST)**: `2026-12-26 09:53:47 IST`
- **Commit Message**: `build(apk): track Savevia release APK v1.0.0 via Git LFS`

### Progression Summary
Configured Git LFS tracking for apk/*.apk in .gitattributes and allowed apk/savevia-1.0.0.apk in .gitignore.
Committed Savevia release APK v1.0.0 (52.8 MB) as a Git LFS object so it can be downloaded directly from GitHub.

### Keylogger Report
Synced release APK v1.0.0 via Git LFS in response to user request for a valid hosted APK link.

---

## [5ddb08f] - 2026-12-25 19:54:03 IST

- **Progression**: `0bc95d4` --> `5ddb08f`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `5ddb08f`
- **Timestamp (IST)**: `2026-12-25 19:54:03 IST`
- **Commit Message**: `feat(savevia): implement bilingual government schemes app, database, launcher icon, and README`

### Progression Summary
Built the Savevia bilingual (English and Tamil) citizen government schemes Flutter app covering splash, onboarding, auth, home, search, eligibility checker, and document checklist.
Integrated SaveviaDatabase SQLite persistence with salted HMAC-SHA256 authentication, activity tracker, scheme comparison, help FAQ, privacy policy, and profile editing.
Configured Android local notifications, updated compileSdk to 37, and replaced the default launcher icon with adaptive and multi-density blue-green-white branding.
Added comprehensive localization/overflow tests, updated .gitignore to exclude large .apk/.aab binaries, and documented architecture and setup in README.md.

### Keylogger Report
Newest log setup/keylogger/Windows/logs/2026-12-25__19-21-49.log (557 B) shows GitHub repository setup for savevia and README review in VS Code.
Earlier logs from 2026-12-24 reflect active development across Prompts 1-25, icon creation, release APK verification, and testing.
Tracked workspace changes match all committed Savevia Flutter source, Android resources, tests, and documentation files.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
