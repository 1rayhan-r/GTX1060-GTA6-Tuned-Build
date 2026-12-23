# GTX 1060 6GB Tuned Build (PascalVODKA v1.1.0-D5D62267)

A community-tuned configuration for running your own copy of the game on an **NVIDIA GTX 1060 6 GB** (Pascal, CC 6.1, no mesh-shader hardware), built from matched A/B testing on the exact hardware.

Current release: **v1.1.0-D5D62267**, a diagnostic follow-up with thinning step-down and async logging. It has **not** been shown faster than v1.0.0 and is not a verified lasting flicker fix. The most recent build with a matched FPS result is **v1.0.0-3453F708** (23.1 FPS vs about 18.5 FPS stock in the matched lot); choose that release if you prioritize demonstrated performance. This is an unofficial community project and is not affiliated with Rockstar, Take-Two, Microsoft, NVIDIA, AMD, or the upstream VODKA projects.

## Quick start

You need your own copy of the game. This repo contains no game files.

1. Choose the [v1.1.0-D5D62267 diagnostic release](https://github.com/1rayhan-r/GTX1060-GTA6-Tuned-Build/releases/tag/v1.1.0-D5D62267) or the [v1.0.0-3453F708 matched-performance release](https://github.com/1rayhan-r/GTX1060-GTA6-Tuned-Build/releases/tag/v1.0.0-3453F708). Download both `vodka.exe` and that release's attached `SHA256SUMS.txt`, then place them next to the scripts. Do not bypass the launcher hash check to switch builds.
2. One-time shader cache build (20-45 min): `powershell -ExecutionPolicy Bypass -File .\Prepare-GTX1060.ps1` (pass `-Game <folder>` if your game is not in `C:\Games\GTA6.Xbox.v1.0.2.1`). It reports free RAM and disk but imposes no resource cutoff; the build is resumable with Ctrl+C. The shader cache can use roughly 5-10 GB, so leave room for it.
3. Play: `powershell -ExecutionPolicy Bypass -File .\Launch-GTX1060-Tuned.ps1` (pass `-GameExe <path>` if needed). The launcher verifies `vodka.exe` against `SHA256SUMS.txt`, asks windowed apps on a fixed idle list to close gracefully, applies the tuned profile, and starts `vodka.exe`. Add `-CheckOnly` to run all preflight checks without launching, `-SkipFreeIdle` to leave other apps open, or `-SkipHashCheck` to use a different build. Before starting the game, the launcher copies `profile\7952987A\saves` to `backups\saves-<timestamp>` and writes a `backups\saves-<timestamp>.sha256` manifest, so you can restore the previous saves if a run goes wrong.

The launcher uses the bundled profile in `profile\7952987A`; saves and settings land under `profile\7952987A\saves` and `profile\7952987A` - back that folder up before changing settings. On the first launch of v1.1.0 the shaders are retranslated for the new build identity: several minutes of loading and hitches is normal.

Before launching, the script compares the copy with the original save files and checks that the originals did not change during the copy. If verification fails, the launcher stops without starting the game.

## Measured results

Measured on a **GTX 1060 6GB**, driver 582.78, MSI Afterburner +153 MHz core / +301 MHz memory at fan 100%, on a 6-core/12-thread AVX2 CPU with 16 GB RAM and an SSD-resident cache. The numbers below were measured on **v1.0.0-3453F708**. v1.1.0-D5D62267 keeps the tuned profile and adds the diagnostic changes listed in [CHANGELOG.md](CHANGELOG.md); its exploratory 720 s run showed a logger-thread stall reduction, a thinning step-down, and zero device removals/order violations. A later confirmation run hit the RAM cutoff, so v1.1.0 has no matched FPS result and does not establish a lasting flicker fix.

| Scene | Stock | v1.0.0 tuned build |
|---|---|---|
| Stationary lot (matched draws band) | ~18.5 FPS | **23.1 FPS** |
| Live play (trailer/yard, on foot) | - | ~20-27 FPS |

"Stock" = the same exe with its default profile at 100% traffic in the matched lot scene; figures are matched-scene medians (draws 4500-5500 band). Zero GPU device removals on v1.0.0 across ~5.5 h of cap128 testing. A later long session on v1.0.0 ended after about 110 minutes with an invalid-read crash (not a device removal); the cause was not established, so restart between long sessions.

**Performance expectations:** results depend heavily on CPU, RAM, storage speed, thermals, and background load. Expect similar numbers only with comparable hardware and a clean background; a stock-clocked card will be somewhat lower, and a weaker CPU or HDD cache will hitch more. Stronger GPUs will generally exceed these numbers, but this profile is tuned specifically for 6 GB VRAM - on larger cards, raise `--card-budget`/`--stream-budget` and resolution for more headroom. Graphics are deliberately low-end (720p FSR, low LODs) while keeping real shadows, NPCs, vehicles and water reflections.

## Gallery

In-game captures on a **GTX 1060 6 GB** running this tuned profile (720p borderless, FSR Performance, low LODs with real shadows, NPCs, vehicles and water reflections). All frames are live gameplay from the author's own copy - no title, menu or poster art. The image is deliberately soft: the game renders internally at low resolution and upscales. The two daylight frames still show the small performance overlay from the capture session in the top-left corner.

![Deck overlooking the water](docs/gallery/01-deck-overlooking-water.png)
*Daytime on the trailer deck, looking out over the water - in-game capture at the tuned profile.*

![Yard with a boat on stands](docs/gallery/02-yard-boat-on-stands.png)
*The yard behind the trailer house, boat hauled out on stands - in-game capture at the tuned profile.*

![Red pickup at a gas station at night](docs/gallery/03-red-pickup-gas-station-night.png)
*Red pickup at the gas station at night - in-game capture at the tuned profile (no overlay).*

![Stilt house at night with a pickup parked underneath](docs/gallery/04-stilt-house-trailer-night.png)
*Stilt trailer house at night, pickup parked underneath - in-game capture at the tuned profile.*

## Tuned profile

Graphics (`profile/7952987A/settings.ini`, 93 settings): LOD scale 0.25, grass LOD 0.25, minimum texture LOD scales, decoration shift 3, all qualities low, RT shadows low, manual mip bias 0.5, small-cull threshold 2, FSR Performance, sharpening 0, exposure -0.75, TAA/motion blur off, frame generation off.

Runtime (launcher): 720p borderless, FSR on / FG off / Reflex off, far shadow-mesh skipped, 34-hash ambient tree skip, traffic density 25%, scratch-on-card upload twins, pre-send list cap 128, send-as-prepared parts=3/min-weight=128, upload-heap retain off, stream budget 2100 MB, card budget 4608 MB, dstorage cache capped at 4 GB.

## Provenance

Unofficial community tuning for the PascalVODKA fork of VODKA. Base projects:

- PascalVODKA: https://github.com/CheatoOfficial/pascalvodka (build fork: https://github.com/1rayhan-r/pascalvodka)
- VODKA upstream: https://github.com/skuza-oss/vodka
- GTX 10 support pack: https://github.com/cicicitroen/pascal-gtx10

**Upstream access notice (2026-12-22):** the `CheatoOfficial/pascalvodka` and `1rayhan-r/pascalvodka` GitHub repositories became unavailable (HTTP 451) following a DMCA takedown request. This repo hosts no game files and no upstream source; it packages the tuned profile, scripts, gallery captures and a prebuilt executable for users who supply their own game copy.

Build lineage:

- **v1.1.0-D5D62267**: diagnostic base on the 3453F708 lineage - thinning step-down, snapshot-only intervals logging, prep measurement (see [CHANGELOG.md](CHANGELOG.md)). Pager-yield pinned off via `LARP_REFUSAL_PARK=1`; recycle/flight/poll features are present but env-off by default in the launcher.
- **v1.0.0-3453F708**: PascalVODKA 0.7.8-presenterfix lineage with PR1659, a pre-send limiter (cap128) and the scratch-twin upload optimization.

## Requirements

- Windows 10/11 (64-bit), a GTX 10-series card with 6 GB VRAM (tuned and tested on a GTX 1060 6GB, driver 582.78), 16 GB RAM recommended.
- Your own copy of the game (this repo contains no game files; the installed game is about 209 GB).
- Plan for about 40 GB free on the cache drive beyond the game/OS/pagefile: the shader cache build can use roughly 5-10 GB and is not auto-pruned, and the launcher caps the dstorage store at 4 GB (`LARP_DSTORAGE_CACHE_GB=4`). Prepare reports free space but does not block on it. An SSD for the cache/run folder is strongly recommended.
- Windows PowerShell 5.1 or later (included with Windows). No installer, no admin rights, and no network access is used by the scripts.

## Troubleshooting

- `ABORT: vodka.exe SHA256 mismatch` - re-download `vodka.exe` from the [v1.1.0-D5D62267 release](https://github.com/1rayhan-r/GTX1060-GTA6-Tuned-Build/releases/tag/v1.1.0-D5D62267); if you intentionally use another build, pass `-SkipHashCheck`.
- `ABORT: cache empty` - run `.\Prepare-GTX1060.ps1` once, then launch again.
- `ABORT: runtime already running` - close the existing game instance first (double-launch is blocked to protect your saves).
- Prepare has no automatic RAM or disk cutoff. If it fails because storage is exhausted, free space and rerun; it is resumable.
- `vodka.exe` is unsigned, so Windows may show an "unknown publisher" prompt. Only download it from the release link above and confirm the SHA256 first.
- Logs are written to `logs\run-<timestamp>.stderr.log` next to the launcher; the monitor writes telemetry CSVs there too (`logs\telemetry-<timestamp>.csv`). Settings messages in the log (e.g. ignored ini values) show exactly what was applied. `logs\launch-abort.log` records blocked double launches.
- The monitor works without `nvidia-smi` on PATH; GPU columns are left blank and CPU/RAM/disk telemetry still logs.
- The launcher runs `scripts\Free-IdleBeforeRun.ps1` before each launch. It asks only windowed processes named `chrome`, `steam`, `Discord`, `Medal`, `RazerCortex` and `ArmouryCrate` to close gracefully (`CloseMainWindow`) and never force-kills anything. It can close apps with unsaved work - pass `-SkipFreeIdle` to the launcher to skip it, or preview with `powershell -ExecutionPolicy Bypass -File .\scripts\Free-IdleBeforeRun.ps1 -WhatIfOnly`. Its report is saved as `logs\preflight-free-<timestamp>.txt`.
- Fresh profile: saves are created under `profile/7952987A/saves` - back that folder up before changing settings or deleting the cache.

## Scripts, privacy and safety

- No script uploads telemetry or makes network calls. Logs, telemetry CSVs, preflight reports and cache files stay in this folder (`logs\`, `cache\`, `profile\`).
- `Monitor-PascalVODKA-Run.ps1` is read-only telemetry: it verifies the PID belongs to this folder's `vodka.exe`, logs CPU/RAM/GPU/disk every second to a local CSV, and never stops or kills the game.
- `Launch-GTX1060-Tuned.ps1` blocks a second launch while `larp`/`vodka` is running, verifies the exe hash, and runs `scripts\Free-IdleBeforeRun.ps1` unless `-SkipFreeIdle` is given.
- `scripts\Validate-Repo.ps1` (run by GitHub Actions on every push/PR) checks scripts parse, required files exist, README counts and hashes match the tree, and no local personal paths or forbidden files are tracked.

## Source notes

- This repo packages the tuned profile, launcher, tooling and a release binary; the full source lives in the upstream projects linked above. Custom changes in the shipped exe:
  - v1.1.0-D5D62267: diagnostic base on 3453F708 (thinning step-down, snapshot-only intervals logging, prep measurement).
  - v1.0.0-3453F708: PascalVODKA 0.7.8-presenterfix + PR1659 + pre-send list limiter (cap128) + scratch-twin upload optimization.
- Measured-and-rejected experiments are intentionally **not** in this build: compaction-skip candidates, pager yield-not-park, Gather-31 shader replacements, FSR Balanced, kept-mips 64, and all frame-generation variants (slower on GTX 1060).

## What is in this repo

| Path | What it is |
|---|---|
| `vodka.exe` (Release asset, not in git) | The tuned build itself - verified against `SHA256SUMS.txt` by the launcher |
| `SHA256SUMS.txt` | SHA256 checksum for the release `vodka.exe` (also attached to the release) |
| `Launch-GTX1060-Tuned.ps1` | One-click launcher (hash check, optional idle cleanup, applies profile, blocks double-launch; `-CheckOnly` for preflight only) |
| `Prepare-GTX1060.ps1` | One-time shader cache build (20-45 min, ~5-10 GB; reports free disk/RAM without cutoffs) |
| `profile/7952987A/settings.ini` | Tuned graphics profile (93 settings) |
| `ambient-live.txt` | Ambient tuning + 34-hash tree skip list |
| `shader-replace/` | 168 shader replacement files used by this profile |
| `fsr/` | AMD FidelityFX upscaler/loader DLLs plus license (frame generation is off; DLL included for completeness) |
| `bindings.ini` | Layer input bindings (F10 -> Controls in game; shipped file is the PascalVODKA default) |
| `input-pascal-play-entry.txt` | Entry input script used by the launcher (presses A during loading to enter the game; safe to remove if you prefer manual input) |
| `Monitor-PascalVODKA-Run.ps1` | Read-only telemetry logger, auto-started by the launcher if present (CSV in `logs/`; never kills the game; works with or without `nvidia-smi`) |
| `scripts/Free-IdleBeforeRun.ps1` | Optional helper run by the launcher before each launch (gracefully closes windowed apps from a fixed list; never touches the game, Defender, or this repo's tools) |
| `scripts/Validate-Repo.ps1`, `.github/` | Repository validation script, CI workflow, issue/PR templates |
| `docs/gallery/` | In-game captures at the tuned profile |
| `CHANGELOG.md`, `LICENSE` | Version history, rejected experiments, and GPL-3.0 license text |

## Verify your download

```powershell
(Get-FileHash .\vodka.exe -Algorithm SHA256).Hash
# v1.1.0-D5D62267 must match SHA256SUMS.txt:
# D5D6226745E9AFD88FCCA7B5A81B0B6C21203AC891937A609FFE34566EB59E6A
Get-Content .\SHA256SUMS.txt
```

The launcher does this check automatically before every run (skip with `-SkipHashCheck` for a different build). The previous v1.0.0-3453F708 release exe hash is `3453F7086BDFEADD44015C265790CA40800C60CCBEEC38B247B465AAD7D0D94A`.

## License

- Scripts, docs, and tuned profile in this repo: GNU GPL-3.0 (see [LICENSE](LICENSE)).
- `fsr/` DLLs: AMD FidelityFX license included at [fsr/amd-fidelityfx-license.md](fsr/amd-fidelityfx-license.md) (binary redistribution terms apply).
- Upstream PascalVODKA, VODKA, and GTX 10 support pack follow their own licenses. No game files are included; `shader-replace/` and `docs/gallery/` are provided for use with your own legally obtained copy of the game.

## Known issues on GTX 10-series 6 GB

- **D3D12 device-removal crashes (2026-12-22):** on a later test build (`release 42`, exe `FA7D3581`, not this release), three long sessions on the same GTX 1060 ended with `0x887A0006` (device hung) or `0x887A0005` (device removed) after 9.5 minutes to 2 h 21 min. All three ran with Afterburner memory overclocks (4303 MHz or 4140 MHz vs 4006 MHz stock), VRAM use reached 5,090-5,456 MB against the 4,608 MB budget, and free RAM was tight. Stock memory clocks and lower budgets (`--stream-budget 1800 --card-budget 4096`) were applied for validation, but no stability or FPS verdict exists yet. If you hit device removal: restore stock clocks, close background apps, restart the game, and attach `logs\run-*.stderr.log` to an issue.
- Long sessions can decay (memory thinning at level 2, occasional 500 ms+ hitch spikes, RAM pressure). If it gets bad, restart the game - a fresh process restores performance. Each launcher run backs up saves to `backups\saves-<timestamp>` first.
- The image is soft by design: internal render is 640x368 upscaled to 720p for FPS. Sharpening is 0 to avoid sparkle; do not enable frame generation on GP106.
- Free RAM dips below 1 GB during the load ramp even on a clean system - close other apps before playing, or let the launcher run `scripts\Free-IdleBeforeRun.ps1` (pass `-SkipFreeIdle` to skip).
- Exposure uses only the title's discrete steps (-0.75 here); arbitrary values are silently ignored by the game.
- PresentMon measurement (2026-12-15) shows the 720p backbuffer presents as 100% Composed Flip with tearing inactive on a 1080p/179Hz display, despite the tearing flag in logs. A 1080p-backbuffer test has not been run yet; the expected FPS effect is small and currently unproven.
