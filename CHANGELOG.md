# Changelog

## v1.1.0-D5D62267 (2026-12-17) - diagnostic follow-up published; FPS status unverified

- Exe `D5D6226745E9AFD88FCCA7B5A81B0B6C21203AC891937A609FFE34566EB59E6A`: diagnostic build (thinning step-down #6865 parts 2+3, snapshot-only intervals logging, prep-measurement #6872) on the 3453F708 base. Pager-yield pinned OFF via `LARP_REFUSAL_PARK=1`; recycle/flights/poll features present but env-off by default in this launcher.
- Exploratory 720s OFF run: intervals burst stall max 9.3 ms on the logger thread vs 37.4 ms before; level 1 was seen after level 2; no_room 1,606 at 720s; zero device removals/order violations. These observations did not establish an FPS gain or a lasting flicker fix.
- The later confirmation run stopped at the RAM cutoff (0.228 GiB free). The public v1.1.0 asset remains available as a diagnostic follow-up, not as a proven faster replacement; it has no matched FPS result and is not a verified lasting flicker fix.
- First launch with this exe retranslates shaders for the new identity (several minutes of loading/hitches is normal).

## Unreleased - tested since v1.0.0, nothing else adopted yet

- The launcher compares SHA-256 manifests of the original and copied saves before starting the game, and aborts if the original save set changes during the copy. Manifests preserve non-ASCII filenames.
- Removed Prepare's automatic free-RAM and free-disk cutoffs at the user's request; it still reports both values and remains resumable. The launcher continues to verify the executable and prevent a second runtime from using the profile.
- Official PascalVODKA v0.9.16 release package downloaded and its SHA-256 recorded; no verified gameplay or performance result is attributed to it, and the public release remains v1.1.0-D5D62267.
- Public tooling: `Launch-GTX1060-Tuned.ps1` now copies `profile\7952987A\saves` to `backups\saves-<timestamp>` with a SHA-256 manifest before each launch; `scripts\Free-IdleBeforeRun.ps1` now writes its report to `logs\preflight-free-<timestamp>.txt` as documented; `.gitignore` excludes `backups/`.
- Stability notes (2026-12-22): three long sessions on a later test build (`release 42`, exe `FA7D3581`, not this release) on the GTX 1060 ended with D3D12 device-removed errors while Afterburner memory overclocks were active and VRAM exceeded the 4,608 MB budget. Stock clocks and lower budgets are under validation; no stability or FPS claim is made for this release from those runs. A later long session on v1.0.0 also ended with an invalid-read crash after about 110 minutes (not a device removal).
- Provenance: `CheatoOfficial/pascalvodka` and `1rayhan-r/pascalvodka` became unavailable on GitHub (HTTP 451, DMCA takedown) on 2026-12-22; this repo hosts no game files or upstream source.
- Compaction-skip, pager yield-not-park, FSR Balanced, kept-mips 64: all matched-A/B tested on the GTX 1060 and rejected (see commit history / docs in repo issues).
- Texture-thread sharding falsified (zero deferred/drain work in drive profiling).
- Diagnostic build (async logging + prep measurement + thinning step-down + input poll + flights cap + recycle) compiled and unit-tested. Its long-run confirmation was cut off for RAM pressure; no performance or lasting-stability verdict was reached.

## v1.0.0-3453F708 (2026-12-14) - best measured GTX 1060 6GB build

- Exe `3453F7086BDFEADD44015C265790CA40800C60CCBEEC38B247B465AAD7D0D94A`: PascalVODKA 0.7.8-presenterfix lineage + PR1659 + pre-send limiter (cap128) + scratch-twin upload optimization.
- Profile: stream budget 2100 MB, card budget 4608 MB, traffic density 25%, FSR Performance at 720p, sharpening 0, exposure -0.75, manual mip bias 0.5, LOD scale 0.25, 34-hash ambient tree skip, upload-heap retain off.
- Measured on GTX 1060 6GB: stationary lot 23.1 FPS vs ~18.5 FPS stock; live play roughly 20-27 FPS; zero GPU device removals across ~5.5 h of testing at cap128.

### Tested on this hardware and intentionally excluded

- Compaction-skip candidates: matched A/B FPS identical, hitches worse (repeat-failure rate far below the pre-registered gate).
- Pager yield-not-park (#6659): bench hitches worse than park (12/1029 ms vs 9/753 ms); freeze scenario not reproduced stationary.
- FSR Balanced: +2.6 ms frame cost (pre-registered gate +0.7 ms) for a marginal sharpness gain.
- Gather-31 shader replacements: +0.2 FPS, below the adoption gate.
- Frame generation (all variants): slower on GP106; disabled in this profile.
