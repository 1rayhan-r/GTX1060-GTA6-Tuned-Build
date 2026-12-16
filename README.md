# GTX 1060 GTA6 Tuned Build (PascalVODKA 3453F708 profile)

The best measured configuration for running this game on an **NVIDIA GTX 1060 6 GB** (Pascal, CC 6.1, no mesh-shader hardware), found through matched A/B testing on the exact hardware.

## Quick start

You need your own copy of the game. This repo contains no game files.

1. Download `vodka.exe` from the [v1.0.0-3453F708 release](https://github.com/1rayhan-r/GTX1060-GTA6-Tuned-Build/releases/tag/v1.0.0-3453F708) and place it in this folder (SHA256 `3453F7086BDFEADD44015C265790CA40800C60CCBEEC38B247B465AAD7D0D94A`).
2. One-time shader cache build (20-45 min): `powershell -ExecutionPolicy Bypass -File .\Prepare-GTX1060.ps1` (pass `-Game <folder>` if your game is not in `C:\Games\GTA6.Xbox.v1.0.2.1`).
3. Play: `powershell -ExecutionPolicy Bypass -File .\Launch-GTX1060-Tuned.ps1` (pass `-GameExe <path>` if needed).

The launcher frees idle resources first, applies the tuned profile below, and starts a fresh profile (play from the beginning; saves land in `profile\7952987A\saves`).

## Measured results (GTX 1060 6GB, driver 582.78, +153 core / +301 mem OC)

| Scene | Stock | This build |
|---|---|---|
| Stationary lot (matched draws band) | ~18.5 FPS | **23.1 FPS** |
| Live play (trailer/yard, on foot) | - | ~20-27 FPS |

Zero GPU device removals across ~5.5 h of cap128 testing. "Stock" = the same exe with its default profile at 100% traffic in the matched lot scene; figures are matched-scene medians (draws 4500-5500 band).

**Performance expectations:** measured with MSI Afterburner +153 MHz core / +301 MHz memory at fan 100%, on a 6-core/12-thread AVX2 CPU with 16 GB RAM and an SSD-resident cache. Expect similar results only with comparable CPU, RAM, storage speed and a clean background load; a stock-clocked card will be somewhat lower, and a weaker CPU or HDD cache will hitch more. Stronger GPUs will generally exceed these numbers, but this profile is tuned specifically for 6 GB VRAM - on larger cards, raise `--card-budget`/`--stream-budget` and resolution for more headroom. Graphics are deliberately low-end (720p FSR, low LODs) while keeping real shadows, NPCs, vehicles and water reflections.

## Gallery

In-game captures on a **GTX 1060 6 GB** running this tuned profile (720p borderless, FSR Performance, low LODs with real shadows, NPCs, vehicles and water reflections). All frames are live gameplay - no title, menu or poster art. The image is deliberately soft: the game renders internally at low resolution and upscales. The two daylight frames still show the small performance overlay from the capture session in the top-left corner.

![Deck overlooking the water](docs/gallery/01-deck-overlooking-water.png)
*Daytime on the trailer deck, looking out over the water - in-game capture at the tuned profile.*

![Yard with a boat on stands](docs/gallery/02-yard-boat-on-stands.png)
*The yard behind the trailer house, boat hauled out on stands - in-game capture at the tuned profile.*

![Red pickup at a gas station at night](docs/gallery/03-red-pickup-gas-station-night.png)
*Red pickup at the gas station at night - in-game capture at the tuned profile (no overlay).*

![Stilt house at night with a pickup parked underneath](docs/gallery/04-stilt-house-trailer-night.png)
*Stilt trailer house at night, pickup parked underneath - in-game capture at the tuned profile.*

## Tuned profile

Graphics (`profile/7952987A/settings.ini`): LOD scale 0.25, grass LOD 0.25, minimum texture LOD scales, decoration shift 3, all qualities low, RT shadows low, manual mip bias 0.5, small-cull threshold 2, FSR Performance, sharpening 0, exposure -0.75, TAA/motion blur off, frame generation off.

Runtime (launcher): 720p borderless, FSR on / FG off / Reflex off, far shadow-mesh skipped, 34-hash ambient tree skip, traffic density 25%, scratch-on-card upload twins, pre-send list cap 128, send-as-prepared parts=3/min-weight=128, upload-heap retain off, stream budget 2100 MB, card budget 4608 MB.

## Provenance

Unofficial community tuning for the PascalVODKA fork of VODKA. Base projects:

- PascalVODKA: https://github.com/CheatoOfficial/pascalvodka
- VODKA upstream: https://github.com/skuza-oss/vodka
- GTX 10 support pack: https://github.com/cicicitroen/pascal-gtx10

The shipped `vodka.exe` is the PascalVODKA 0.7.8-presenterfix lineage with PR1659, a pre-send limiter (cap128) and the scratch-twin upload optimization applied. Follow the upstream licenses (see included AMD FidelityFX license for the FSR DLLs). Not affiliated with Rockstar, Take-Two, Microsoft, NVIDIA or AMD.

## Requirements

- Windows 10/11 (64-bit), GTX 10-series card with 6 GB VRAM (tuned and tested on a GTX 1060 6GB, driver 582.78), 16 GB RAM recommended.
- Your own copy of the game (this repo contains no game files).
- At least ~40 GB free disk on the cache drive beyond the game/OS/pagefile (the game itself is ~209 GB; generated caches grow to ~5-10 GB and are not auto-pruned). The launcher caps the dstorage store at 4 GB (`LARP_DSTORAGE_CACHE_GB=4`). An SSD for the cache/run folder is strongly recommended; the one-time prepare takes 20-45 minutes.

## Troubleshooting

- `ABORT: cache empty` - run `.\Prepare-GTX1060.ps1` once, then launch again.
- `ABORT: runtime already running` - close the existing game instance first (double-launch is blocked to protect your saves).
- Logs are written to `logs\run-<timestamp>.stderr.log` next to the launcher; the monitor writes telemetry CSVs there too. Settings messages in the log (e.g. ignored ini values) show exactly what was applied.
- Fresh profile: saves are created under `profile\7952987A\saves` - back that folder up before changing settings.

## Source notes

- This repo packages the tuned profile, launcher and a release binary; the full source lives in the upstream projects linked above. Custom changes in the shipped exe, on top of PascalVODKA 0.7.8-presenterfix + PR1659: a pre-send list limiter (cap128) and the scratch-twin upload optimization.
- Measured-and-rejected experiments are intentionally **not** in this build: compaction-skip candidates, pager yield-not-park, Gather-31 shader replacements, and all frame-generation variants (slower on GTX 1060).

## What is in this repo

| Path | What it is |
|---|---|
| `vodka.exe` (Release asset, not in git) | The tuned build itself - verify with `SHA256SUMS.txt` |
| `Launch-GTX1060-Tuned.ps1` | One-click launcher (frees idle resources, applies the profile, blocks double-launch) |
| `Prepare-GTX1060.ps1` | One-time shader cache build (20-45 min, ~5 GB) |
| `profile/7952987A/settings.ini` | Tuned graphics profile (93 settings) |
| `ambient-live.txt` | Ambient tuning + 34-hash tree skip list |
| `shader-replace/` | 168 shader replacement files used by this profile |
| `fsr/` | AMD FidelityFX upscaler/loader DLLs (frame generation is off; DLL included for completeness) |
| `Monitor-PascalVODKA-Run.ps1` | Telemetry logger, auto-started by the launcher if present (CSV in `logs/`, never kills the game; needs `nvidia-smi` on PATH) |
| `bindings.ini` | Layer input bindings (F10 -> Controls in game; shipped file is the PascalVODKA default) |
| `scripts/Free-IdleBeforeRun.ps1` | Idle-resource cleanup run by the launcher before each launch (closes common idle apps; never touches the game, Defender, or this repo's tools) |
| `input-pascal-play-entry.txt` | Entry input script used by the launcher (presses A during loading to enter the game; safe to remove if you prefer manual input) |
| `CHANGELOG.md` | Version history and rejected experiments |

## Verify your download

```powershell
(Get-FileHash .\vodka.exe -Algorithm SHA256).Hash
# must match the line in SHA256SUMS.txt: 3453F7086BDFEADD44015C265790CA40800C60CCBEEC38B247B465AAD7D0D94A
```

## Known issues on GTX 10-series 6 GB

- Long sessions can decay (memory thinning at level 2, occasional 500 ms+ hitch spikes, RAM pressure). If it gets bad, restart the game - a fresh process restores performance.
- The image is soft by design: internal render is 640x368 upscaled to 720p for FPS. Sharpening is 0 to avoid sparkle; do not enable frame generation on GP106.
- Free RAM dips below 1 GB during the load ramp even on a clean system - close other apps before playing (the launcher can auto-free common idle apps if `C:\GTX1060-Run\scripts\Free-IdleBeforeRun.ps1` exists).
- Exposure uses only the title's discrete steps (-0.75 here); arbitrary values are silently ignored by the game.
- PresentMon measurement (2026-12-15) shows the 720p backbuffer presents as 100% Composed Flip with tearing inactive on a 1080p/179Hz display, despite the tearing flag in logs. A 1080p-backbuffer test is queued behind that finding; expected FPS effect is small and currently unproven.

