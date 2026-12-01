<p align="center">
  <span style="font-size:64px">🦋</span>
</p>

<h1 align="center">RAZDA4A XEN</h1>

<p align="center">
  Open-source Direct3D 12 runtime &amp; GUI launcher for AMD RDNA2+.<br>
  <b>Wave 15</b> · <b>13–20 native / 26–40 FG</b> (Ryzen 5 5600 + 16 GB SAM, in motion) · <b>~31 native / 62–63 FG</b> (Ryzen 7 7800X3D)
</p>

<p align="center">
  <img alt="Release: Wave 15" src="https://img.shields.io/badge/release-Wave%2015-2ea44f">
  <a href="https://github.com/crossducking/RAZDA4A-XEN/archive/refs/heads/main.zip"><img alt="Download main ZIP" src="https://img.shields.io/badge/download-main%20ZIP-0969da"></a>
  <a href="https://github.com/crossducking/RAZDA4A-XEN/tree/release/stage38-main"><img alt="Source code on release/stage38-main" src="https://img.shields.io/badge/source-stage38--main-6f42c1"></a>
  <a href="LICENSE"><img alt="License GPL-3.0-or-later" src="https://img.shields.io/badge/license-GPL--3.0--or--later-blue"></a>
</p>

<p align="center">
  <b>English</b> · <a href="README.ru.md">Русский</a>
</p>

## About & Branch Guide (`main` vs `release/stage38-main`)

**RAZDA4A XEN** is an open-source Direct3D 12 compatibility runtime and desktop launcher tuned for **6-core CPUs, 16 GB RAM, and 8–16 GB AMD RDNA2/3/4 GPUs** on Windows 10/11 and Linux (Proton). This repository contains **no game files** — you must supply your own copy.

- **`main` (you are here) — Ready-to-play release:** prebuilt runtime (`RAZDA4A_XEN.exe`), GUI launcher (`RAZDA4A XEN Launcher.exe`), required DLLs, and clean presets. Download, unpack, play.
- **[`release/stage38-main`](https://github.com/crossducking/RAZDA4A-XEN/tree/release/stage38-main) & [`dev`](https://github.com/crossducking/RAZDA4A-XEN/tree/dev) — 100% full source code:** active Wave 15 Rust runtime + `.NET 8 WPF` launcher sources, telemetry, and tests. Don't trust prebuilt `.exe` files? Grab `release/stage38-main` and compile everything yourself — no hard feelings.

## How to Launch (Quick Start)

1. Download [**`main.zip`**](https://github.com/crossducking/RAZDA4A-XEN/archive/refs/heads/main.zip) and extract the entire folder to an SSD (keep `D3D12\`, `fidelityfx\`, and `presets\` beside the executables).
2. Start **`RAZDA4A XEN Launcher.exe`** *(requires [.NET 8 Desktop Runtime](https://dotnet.microsoft.com/en-us/download/dotnet/8.0))* **or** **`RAZDA4A XEN.bat`** *(zero prerequisites)* — or double-click a one-click preset (`presets\1_Main_Native_Zero_Latency.bat` for pure native, `presets\2_Main_FrameGen_2x_Smooth.bat` for smooth 2x FG). Do **not** launch your game `.exe` directly.
3. Point the launcher to your unpacked game `.exe`, run **Warm Shaders** (`warm_shaders.bat`) once after your first short boot, leave the **Main** profile selected (Pure Native by default, or check **Frame Generation** for smooth 2x), and hit **Launch**.

Controls: **`F2`** or **`~`** toggles mouse-look (`Esc` unlocks cursor), **`F3`** toggles the dual `NATIVE / FG` FPS HUD. Full preset & Linux guide: [How to Run](docs/en/running.md).

## What's New in Wave 15

- **Eliminated WDDM Upload Pool Leak (`-95.8%` Median Kernel Allocation Time)**: fixed a critical upload-buffer recycling order bug and kept warm memory pool floors on 16 GB RAM PCs, cutting median per-frame WDDM allocation overhead from `16.3 ms` down to `0.7 ms` and halving worst-case streaming freeze peaks.
- **Template Descriptor Caching & Batched Copies**: content-addressed 128-bit descriptor tables, per-material SRV template reuse across per-draw constant buffers, and multi-range descriptor batching slash worker CPU overhead (`-55%..78%` table mirror cost) while keeping `0.00 ms` gameplay shader-wait freezes.
- **Faster World Streaming, RDNA 4 Compute & Audio**: batched physical page scatter mapping (`-84%` remap calls, `-6..12 s` faster world load), full-rate RDNA 4 ARX GPU page comparison, and an `O(1)` lookup-table audio decoder free scarce CPU headroom on 6-core processors.
- **Zero-Clutter Launcher & Built-In 120-Column Telemetry**: one clean **Main** profile out of the box (Pure Native or one-click 2x FrameGen) with 100% intact vehicle doors, textures, and optional per-frame CSV profiling.

### Measured Performance (Native FPS vs. Frame Gen)

| Test Bench | Native FPS (FG OFF) | Displayed FPS (FSR FG 2x) | Notes |
|---|---:|---:|---|
| **Ryzen 5 5600 + RX 9060 XT 16 GB** (16 GB RAM, SAM) | **12.9–20** | **26–40** | Active walking & open-world city (`Main`) |
| **Ryzen 7 7800X3D + RX 9060 XT 16 GB** | **~31** | **62–63** | 8-core X3D reference |
| **Ryzen 5 5500X3D + RX 7600 8 GB** | **12.7** | **24.86** | Safe Mode (`presets\4_*`) |

Frame Generation doubles displayed frames only; native FPS is unchanged. Full wave tables: [Performance](docs/en/performance.md).

## Requirements

- **GPU:** AMD RDNA2 / RDNA3 / RDNA4 (RX 6000 / 7000 / 9000, DX12 Ultimate + Mesh Shaders). NVIDIA, Intel Arc, RDNA1, and ≤4 GB cards are **not** supported here *(NVIDIA community fork: [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA))*.
- **CPU:** Any `x86-64-v3` CPU (AMD Zen 2–5 or Intel Haswell–Arrow Lake).
- **RAM & Storage:** 16 GB RAM + NVMe/SATA SSD (HDD unsupported; tight commit → `pagefile_16gb_ram.ps1`).
- **OS:** Windows 10 / 11 or Linux via Proton / VKD3D-Proton.

> Windows Defender may flag unsigned GitHub ZIPs as a false positive. Always verify hashes against [`SHA256SUMS.txt`](SHA256SUMS.txt) or build from [`release/stage38-main`](https://github.com/crossducking/RAZDA4A-XEN/tree/release/stage38-main).

## Documentation

- [How to Run, Presets & Linux](docs/en/running.md)
- [Performance & Benchmarks](docs/en/performance.md)
- [FAQ, Hardware & Troubleshooting](docs/en/faq-and-troubleshooting.md)
- [Technical Changelog (Wave 15 & History)](docs/en/changelog.md)
- [Security, Checksums & Build from Source](docs/en/security-and-build.md)

## Credits & License

Derived from [VIctory](https://github.com/Marvisak/VIctory) by Marvisak under **GPL-3.0-or-later** ([LICENSE](LICENSE)). Community contributions: `nathanbzrr` (8 GB Safe Mode), community PR authors, and [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA).
