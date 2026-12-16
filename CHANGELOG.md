# Changelog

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
