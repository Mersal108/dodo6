**English** · [Русский](../ru/performance.md)

# Performance & Benchmarks (Wave 15)

[Back to README](../../README.md)

All benchmarks strictly separate **Native FPS (Frame Generation OFF)** from **Displayed FPS (FSR 3.1.6 Frame Gen 2x)**. Frame Generation smooths visual output only; native rendering speed determines input latency and real frame pacing.

## 1. Main 6-Core Bench — Wave 15 (16 GB RAM / 16 GB VRAM + SAM)

**Hardware:** AMD Ryzen 5 5600 (6C/12T), Radeon RX 9060 XT 16 GB (RDNA4, 16 GB Smart Access Memory active), 16 GB DDR4, NVMe SSD, Windows 10 (19045) + Agility SDK `1.620.2`, 1080p Series S, RT OFF, warm shader cache.

| Scene / Configuration | Native FPS | Frame Time (`p50` / `p99`) | Draws/frame | GPU Busy | Displayed FPS (FG 2x) |
|---|---:|---:|---:|---:|---:|
| **Continuous 70s Walking & Camera Sweep — Wave 15 Main (`FG=0`)** | **12.9 avg (5.84 1% low)** | **70.7 ms / 171.3 ms** | 5,860–14,135 | **72.7%** | **~26** |
| **Continuous 70s Walking & Camera Sweep — Pre-Wave 15 Baseline** | 12.17 avg (5.45 1% low) | 74.1 ms / 183.5 ms (max 793 ms) | 5,800–13,500 | 68.9% | ~24 |
| **Open World City (Steady Warm District) — Main (`FG=0`)** | **17.8–19.9** | **52.0–56.1 ms / 77.8–92.1 ms** | 4,300–7,700 | **~70%** | **35–40** |
| **Heavy Dense City Center (10k draws) — Main (`FG=0`)** | **16.3–17.0** | **58.4–59.6 ms / 83.3–95.8 ms** | **10,000+** | 62–65% | **32–34** |

Key Wave 15 telemetry-verified wins in active movement on the 6-core bench:
- **`-95.8%` median WDDM allocation overhead (`16.30 ms -> 0.69 ms`):** fixing `Deferred::drop` upload-buffer recycling and preserving warm pool floors cut worst-case streaming freeze peaks in half (`792.9 ms -> 399.0 ms`).
- **Faster descriptor binding & zero PSO freezes:** 128-bit content-addressed `FreshTable`, `TemplateTable` SRV reuse, and batched `CopyDescriptors` slashed table mirror overhead by **55–78%** (`24.8 ms -> 4.4–10.6 ms`) with `0.00 ms` cold-PSO stalls.
- **Faster streaming & lower CPU load:** batched physical page scatter mapping (`-84%` remap calls, `6–12 s` faster world load) + `O(1)` 10-bit audio decoding keep 6C/12T CPU utilization around `73%` (`0` OOM crashes).

## 2. Reference 8-Core X3D Bench

**Hardware:** AMD Ryzen 7 7800X3D + Radeon RX 9060 XT 16 GB.

| Mode | FPS |
|---|---:|
| **Native (FG OFF)** | **~31** |
| **Displayed (FSR FG 2x)** | **62–63** |

## 3. 8 GB VRAM Safe Mode (PR #1 by `nathanbzrr`)

**Hardware:** AMD Ryzen 5 5500X3D, Radeon RX 7600 8 GB, 32 GB DDR4, Windows 11, 1080p, `presets\4_Safe_Mode_8GB_12GB_VRAM.bat`, 180 s continuous run.

| Metric | Before 8 GB Fit | Safe Mode |
|---|---:|---:|
| **Native FPS (FG OFF equiv.)** | 3.67 | **12.7** |
| **Displayed FPS (FSR FG 2x)** | 7.32 | **24.86** |
| Frame time | p99 1047.30 ms | mean 79.01 ms, p50 68.90 ms, p99 **242.26 ms** |
| VRAM peak | 6548 MB | **6169 MB** (live budget 5934–5981 MB, `0` errors, `0` OOM) |

## See Also

- [How to Run, Presets & Linux](running.md)
- [FAQ, Hardware & Troubleshooting](faq-and-troubleshooting.md)
- [Technical Changelog](changelog.md)
- [Security, Checksums & Build from Source](security-and-build.md)
