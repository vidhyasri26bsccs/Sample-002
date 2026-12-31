# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [d203168] - 2026-12-31 22:10:04 IST

- **Progression**: `ef63318` --> `a1535c9` --> `d203168`
- **Old Commit Hash**: `ef63318`
- **New Commit Hash**: `d203168`
- **Timestamp (IST)**: `2026-12-31 22:10:04 IST`
- **Commit Message**: `docs(readme): correct launcher icon note and ignore Kotlin cache`

### Progression Summary
Removed the non-existent `assets/icon.png` entry from the README project tree and added a short Launcher Icon section explaining how to supply one and run `flutter_launcher_icons`.
Added `/.kotlin` to `Source-Code/android/.gitignore` so the Gradle Kotlin cache no longer shows up as untracked build output.

### Keylogger Report
The newest session log remains setup/keylogger/Windows/logs/2026-12-31__22-01-12.log; it still contains only the "is the app is created" prompt and later Chrome activity, not these documentation edits.
Older logs are retained locally with the folder kept by `.gitkeep`; keylogger helper scripts are still absent from setup/keylogger/Windows.

---

## [ef63318] - 2026-12-31 22:06:57 IST

- **Progression**: `1117ea3` --> `3083c49` --> `ef63318`
- **Old Commit Hash**: `1117ea3`
- **New Commit Hash**: `ef63318`
- **Timestamp (IST)**: `2026-12-31 22:06:57 IST`
- **Commit Message**: `docs: refresh READMEs, resolve setup docs and ignore local artifacts`

### Progression Summary
Rewrote the root README for CaregiverCare with the app description, feature list, offline storage and reminder notes, setup/run/test/build commands, privacy notes and release details, and refreshed the Source-Code and apk READMEs.
Resolved the committed merge-conflict markers in setup/AGENTS.md, setup/COMMIT_COMMAND.md and setup/README.md in favour of the single `.agents/` skill layout wired through opencode.json.
Extended the root .gitignore so keylogger logs, `android/local.properties`, and release APK/AAB artifacts stay local, and added `.gitkeep` so the logs folder remains tracked.

### Keylogger Report
The newest session log is setup/keylogger/Windows/logs/2026-12-31__22-01-12.log (2.5 KB at the time of this commit); it captures the "is the app is created" chat prompt in Chrome plus later browser game input and does not contain the documentation edits.
Earlier logs in the folder record the prior UI and persistence sessions; they remain on disk but are no longer tracked by Git.
The keylogger helper scripts (build.ps1/run.ps1/check.ps1) are not present in setup/keylogger/Windows, so keylogger build/run status could not be verified with check.ps1.

---

## [1117ea3] - 2026-12-31 22:06:36 IST

- **Progression**: `64cf4b0` --> `1117ea3`
- **Old Commit Hash**: `64cf4b0`
- **New Commit Hash**: `1117ea3`
- **Timestamp (IST)**: `2026-12-31 22:06:36 IST`
- **Commit Message**: `feat(app): add offline persistence, live data and local reminders`

### Progression Summary
Added on-device `SharedPreferences` persistence with `ChangeNotifier` stores for settings, respite, tasks, community and wellbeing, seeded on first launch and hydrated before the first frame.
Connected every screen to live data: dashboard, respite add/edit/delete and reminder preferences, task assignment, status filters and shared overview, community posts/reactions/comments, profile settings, self-check scoring/history and relaxation timers.
Added local respite reminder scheduling with `flutter_local_notifications` and `timezone` (Android desugaring, manifest receivers and notification icon) and fixed the welcome tagline to "Care for others, Care for yourself".
Expanded the test suite to 83 passing model, store and widget tests (`flutter analyze` clean) and removed stale tracked keylogger logs from the index.

### Keylogger Report
The newest session log is setup/keylogger/Windows/logs/2026-12-31__22-01-12.log, which records the user typing "is the app is created" and later Chrome window activity; it does not contain the implementation edits.
Earlier logs in the same folder cover the previous UI and persistence work; those tracked logs were removed from Git tracking in this commit and remain on disk.
The keylogger helper scripts (build.ps1/run.ps1/check.ps1) are not present in this copy of setup/keylogger/Windows, so no fresh keylogger check could be run.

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
