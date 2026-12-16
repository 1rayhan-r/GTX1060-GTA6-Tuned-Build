<!--
Proposed destination: .github/pull_request_template.md (staged draft in fps-round33/repoqa, not yet in repo).
-->

## What this PR changes
<!-- One paragraph. Link related issues. Say explicitly if it touches scripts, profile, docs, or the release binary. -->

## Type
- [ ] Docs / README only
- [ ] Launcher/Prepare/Monitor script
- [ ] settings.ini profile
- [ ] ambient-live.txt / input script / shader-replace
- [ ] New vodka.exe binary (releases only - never commit the .exe; see checklist)

## Hardware + method (required for any performance/FPS claim)
- GPU model + VRAM, driver version:
- CPU / RAM / storage (SSD/HDD) for game + cache:
- Clocks during testing (stock or OC values + fan %):
- Scene(s) tested and how (stationary/moving, duration, measurement tool):
- Before/after numbers with run counts (single runs are not evidence - say so if that is all you have):
- Side effects checked (hitches, device removals, free-RAM floor, save safety):
<!-- If you have no measurements, say "no performance claim" - do not put FPS numbers in the PR title/body. -->

## Checklist
- [ ] No game files, saves, cache/, logs/, or vodka.exe committed (see .gitignore); no absolute personal paths added to tracked files.
- [ ] If vodka.exe changed: new SHA256 recorded in SHA256SUMS.txt and README/CHANGELOG updated; release asset replaced on the tagged GitHub release (not in git).
- [ ] CHANGELOG.md updated (version/date/what changed; rejected experiments noted with reason if applicable).
- [ ] README updated if steps, requirements, paths, defaults, or known issues changed; every path/count in the README re-verified against the tree.
- [ ] Scripts tested from a clean clone folder (Prepare completed, launcher starts, ABORT messages still accurate).
- [ ] Personal data redacted from any logs/screenshots attached.

## Screenshots/logs
<!-- Optional. For gallery changes: confirm captures are live gameplay at the tuned profile and note any overlay visible. -->

