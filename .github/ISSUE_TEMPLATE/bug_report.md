---
name: Bug / does-not-run report
about: Game/launcher fails, wrong FPS, glitch, or crash on GTX 10-series 6 GB
title: "[Bug] <short symptom> - <GPU model>"
labels: bug
assignees: []
---

<!--
Proposed destination: .github/ISSUE_TEMPLATE/bug_report.md (staged draft in fps-round33/repoqa, not yet in repo).
For a performance report, still use this form and fill the Measured section.
Do NOT attach game files, saves, or account data. Redact usernames/absolute personal paths from logs before pasting.
-->

## Summary
<!-- One or two sentences: what happened vs what you expected. -->

## Hardware (required - FPS numbers are meaningless without it)
- GPU model + VRAM (e.g. GTX 1060 6 GB):
- Driver version (tested baseline in README: 582.78):
- CPU (cores/threads):
- RAM (GB):
- Game + cache on SSD or HDD:
- Windows version:
- Overclock applied? (core/mem MHz and fan %, or "stock"):

## Build identity (required)
- Repo release/tag used (e.g. v1.0.0-3453F708):
- vodka.exe SHA256 matches SHA256SUMS.txt? (yes/no - see README "Verify your download"):
- Did you run Prepare-GTX1060.ps1 to completion (20-45 min)?
- Launch command used (note any -Game / -GameExe overrides; folder names only, no personal paths):

## Steps to reproduce
1.
2.
3.

## Expected vs actual
- Expected:
- Actual (exact error text verbatim, e.g. "ABORT: cache empty" / "ABORT: runtime already running"):

## Measured (only for performance reports)
- Scene/location and activity (stationary vs moving, on foot/driving):
- FPS and measurement tool (in-game overlay / Afterburner / monitor CSV):
- Baseline number and exactly what "stock" meant (build, settings, clocks):
- Session length and hitch/free-RAM behaviour observed:

## Logs (redacted)
- logs/run-<timestamp>.stderr.log (relevant excerpt, not the whole file if huge):
- Monitor telemetry CSV name/range, if you ran the monitor:
- Anything already tried (re-run Prepare, lower background load, stock clocks, fresh process):

## Anything else

