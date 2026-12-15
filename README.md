# GTX 1060 GTA6 Tuned Build (PascalVODKA 3453F708 profile)

The best measured configuration for running this game on an **NVIDIA GTX 1060 6 GB** (Pascal, CC 6.1, no mesh-shader hardware), found through matched A/B testing on the exact hardware.

## Quick start

You need your own copy of the game. This repo contains no game files.

1. Download `vodka.exe` from the [v1.0.0 release](releases) and place it in this folder (SHA256 `3453F7086BDFEADD44015C265790CA40800C60CCBEEC38B247B465AAD7D0D94A`).
2. One-time shader cache build (20-45 min): `powershell -ExecutionPolicy Bypass -File .\Prepare-GTX1060.ps1` (pass `-Game <folder>` if your game is not in `C:\Games\GTA6.Xbox.v1.0.2.1`).
3. Play: `powershell -ExecutionPolicy Bypass -File .\Launch-GTX1060-Tuned.ps1` (pass `-GameExe <path>` if needed).

The launcher frees idle resources first, applies the tuned profile below, and starts a fresh profile (play from the beginning; saves land in `profile\7952987A\saves`).

## Measured results (GTX 1060 6GB, driver 582.78, +153 core / +301 mem OC)

| Scene | Stock | This build |
|---|---|---|
| Stationary lot (matched draws band) | ~18.5 FPS | **23.1 FPS** |
| Live play (trailer/yard, on foot) | - | ~20-27 FPS |

Zero GPU device removals across ~5.5 h of cap128 testing. Graphics are deliberately low-end (720p FSR, low LODs) while keeping real shadows, NPCs, vehicles and water reflections.

## Tuned profile

Graphics (`profile/7952987A/settings.ini`): LOD scale 0.25, grass LOD 0.25, minimum texture LOD scales, decoration shift 3, all qualities low, RT shadows low, manual mip bias 0.5, small-cull threshold 2, FSR Performance, sharpening 0, exposure -0.75, TAA/motion blur off, frame generation off.

Runtime (launcher): 720p borderless, FSR on / FG off / Reflex off, far shadow-mesh skipped, 34-hash ambient tree skip, traffic density 25%, scratch-on-card upload twins, pre-send list cap 128, send-as-prepared parts=3/min-weight=128, upload-heap retain off, stream budget 2100 MB, card budget 4608 MB.

## Provenance

Unofficial community tuning for the PascalVODKA fork of VODKA. Base projects:

- PascalVODKA: https://github.com/CheatoOfficial/pascalvodka
- VODKA / Larp upstream: https://github.com/larpcity/larp and https://github.com/skuza-oss/vodka
- GTX 10 support pack: https://github.com/cicicitroen/pascal-gtx10

The shipped `vodka.exe` is the PascalVODKA 0.7.8-presenterfix lineage with PR1659, a pre-send limiter (cap128) and the scratch-twin upload optimization applied. Follow the upstream licenses (see included AMD FidelityFX license for the FSR DLLs). Not affiliated with Rockstar, Take-Two, Microsoft, NVIDIA or AMD.
