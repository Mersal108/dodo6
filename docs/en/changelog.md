**English** · [Русский](../ru/changelog.md)

# Technical Changelog (Wave 16 & History)

[Back to README](../../README.md)

## Wave 16 (Current `main` Release — Stable Frame Rate on 16 GB / NVIDIA)

Source: [`release/stage38-main` @ `0bc4c99`](https://github.com/Mersal108/RAZDA4A-XEN/tree/release/stage38-main). Built with `-C target-cpu=x86-64-v3`.

### Frame Rate Consistency & Memory
- **Ended the random 11-vs-20 fps runs:** about half of all runs used to get stuck near 11 fps in the same scene. The freeing thread (`victory-bury`) spent 70% of its time destroying GPU buffers in the kernel and fell seconds behind; finished lists then kept holding their per-view byte copies, the reuse pool ran dry and every copy (~300 a frame) became a new kernel allocation. Destruction now runs on two `victory-destroy` threads (`VICTORY_DESTROY_THREADS`, default 2). In tests, 6 of 6 runs held 20-21 fps in the intro.
- **Shared-copy pool reworked:** buckets by size and evicts its oldest entries when full (it used to refuse new entries once filled with sizes no longer asked for, and searched ~20,000 entries per request).
- **Per-view byte copies swept regularly** (`VICTORY_EXACT_SWEEP_EVERY`, default 2048), so their cache can no longer balloon to ~90,000 copies.
- **Pinned shared GPU memory down from 5-6 GB to ~1.2 GB** (HUD `SHARED`), freeing RAM on 16 GB PCs.

### Diagnostics
- In-process sampling profiler that needs no administrator rights (`VICTORY_SAMPLER=<ms>`, `_DELAY`, `_SECS`, `_OUT`).
- New per-frame log lines: shared-copy pool hits/misses, submission waits for in-flight GPU work and why card steps were refused.
- Experimental switches, off by default: `VICTORY_FILL_FORWARD`, `VICTORY_JOIN_READS`, `VICTORY_PIX`, `VICTORY_LIST_VIEWS_WAYS`, precompiled pipeline decoders (`VICTORY_PRECOMPILED_COMPUTE` / `_GRAPHICS`, unfinished).

## Wave 15 (Stage 3.8+ Telemetry-Driven P0–P2)

### GPU Runtime, Descriptors & Memory Pools
- **Fixed `Deferred::drop` Upload Pool Leak (`-95.8%` Median WDDM Allocation Overhead):** explicitly drops `closed_front`, `copies`, `kept`, `backs`, and `texture_backs` before `give_uploads(reusable)` so 100% of single-reference upload buffers return to the warm pool instead of calling WDDM `CreateCommittedResource` (`d3d_alloc_ms` median cut from `16.30 ms` to `0.69 ms`, worst-case freeze spike cut in half from `792.9 ms` to `399.0 ms`).
- **128-bit Content-Addressed `FreshTable` & `TemplateTable` SRV Reuse:** replaces transient ring-address table keys with collision-free 128-bit record content hashes (`RecordHash128`) and caches per-recording SRV/UAV descriptor templates (`TemplateSlot`) across draws that only vary `inline_constant` CBVs, skipping redundant `ListViews` lookups and readiness scans.
- **Batched `mirror_title_from_listed` & Multi-Range `CopyDescriptors`:** copies cached `ListViews` descriptors into title slots in coalesced batches instead of issuing per-slot `CreateShaderResourceView` + `CopyDescriptorsSimple(1)` calls (`TBL_MIR_AFTER` cut by **55–78%**, `COM_COPY_DESC_SIMPLE` cut by **7×** in `copy_runs`).
- **RDNA 4 ARX `CARD_COMPARE` & Warm 16 GB RAM Pool Floors:** replaces quarter-rate 32-bit multiplies and serial single-lane reduction with a full-rate ARX mixer + 6-step parallel LDS tree reduction, lowers minimum `send::memory` blocks from `8 MiB` to `1 MiB`, and preserves warm pool floors under commit pressure.
- **Unified Gameplay PSO & Backlog-Aware Texture Stage Caps (`d0bbec9`):** enforces a `14 ms` global per-frame cold-PSO wait cap (`0.00 ms` gameplay PSO stalls), scales gameplay texture staging dynamically with overdue queue depth (`-48%` peak `tex_waiting`), preserves `3.0–4.5 s` unmap-remap grace for relocated character/face pages on 16 GB RAM hosts, tracks `root_uav` buffer writes in `safe_diff_send` for 100% morph/skinning mesh integrity, and mirrors bindless texture slots (`tex_mask`) on cross-address `FreshTable` hits.

### HLE Streaming, Audio & Telemetry
- **Batched `XMemMapPhysicalPagesScatter` & Fast Remap Skips:** enables contiguous page scatter batching even with `VICTORY_MAP_THREADS=1` and skips no-op / identical page mappings before acquiring `title_memory_remapping()` (`-84%` remap calls, `-54%` peak remap stall, `6–12 s` faster world boot).
- **`O(1)` 10-Bit Huffman XMA Audio Decoder:** adds a 1024-entry L1 VLC lookup table, `u64` big-endian bit-buffer refills, and an active-voice bitset in `Xma::pump()`.
- **Built-In 120-Column Per-Frame Telemetry & `PHASE2_FLAGS`:** optional `VICTORY_PHASE2_PROFILE=1` + `VICTORY_FRAME_CSV` instrumentation with per-frame OS paging/IO/CPU, HLE streaming, and D3D12 wait-span counters.

## Wave 14 (Stage 3.8)

### Engine, CPU & Memory
- **`ro_tex_epoch` SRV invariance & 256-slot UAV-aware `FreshTable`:** avoids invalidating read-only world texture readiness across RTV/DSV/UAV transitions and skips duplicate `early_textures` passes (`-93.5%` `early_t`, `-40%` `TBL_FRESH_HIT`).
- **`SharedShadowPool` & 16 GB RAM pool floor:** recycles temporary shadow buffers on `victory-bury` and eliminates 1 Hz upload-pool wipe thrashing (`-542x` WDDM kernel allocation churn, `-3.7 GB` RAM working set).
- **Sparse NVMe physical sections (`FSCTL_SET_SPARSE`) & 16 GB Smart Access Memory (`VICTORY_STAGING_BAR=1`):** saves `~3.5 GB` Windows commit charge and unlocks `+735..+955 MB` local DXGI GDDR6 budget with D3D12 Agility SDK `1.620.2`.
- **Virtualized Console Thread Affinity (`VICTORY_STAGE3_UNPIN_AFFINITY=1`) & 6-Core Tuning:** lets the OS scheduler spread 15 title threads cleanly across 6C/12T CPUs (`THIN_THREADS=5`, `LAND_THREADS=2`, `WIDE_SPIN=0`, `LANE_CORE=1`).
- **Full Vehicle/Door Coherency & Cold-PSO Caps:** `VICTORY_WC_KEEP_STORES=1`, `VICTORY_WC_NO_BACK_MIN_KB=256`, `VICTORY_JOIN_PARTS=12`, EMA host FrameGen timing (`VICTORY_FRAMEGEN_EMA=1`), and `Pending::waited_cold` single-touch wait caps.
- **Streamlined Zero-Clutter Launcher:** promoted the verified Stage 3.8 configuration to the default **Main** profile and removed unstable experimental `PORT_CBV` profiles/toggles.

## Wave 13

### Launcher, UX & Branding
- **New `.NET 8 WPF` GUI Launcher v1 (`RAZDA4A XEN Launcher.exe`):** zero external NuGet dependencies, dark graphite theme with custom dark ComboBox template, First-Run Wizard, GPU/VRAM/RAM/pagefile/Smart App Control diagnostics, live Wave badge + SHA-256 verification against `SHA256SUMS.txt`, Customizer with inline descriptions, Warm Shaders runner, Save Backup/Restore, UAC Pagefile helper, and offline sanitized bug-report zip with preview.
- **Opt-in Startup Intro Skip (`VICTORY_SKIP_INTRO=1`):** fast-forwards startup Bink boot clips in memory (`BinkWait`/`BinkNextFrame` hook) and auto-disables once 3D gameplay rendering starts (`>= 200` draws/frame).
- **Automatic Live Shader Compilation Banner:** displays `COMPILING SHADERS: N LEFT — PLEASE WAIT` at the top of the viewport whenever PSO pipelines compile in the background, even with F3 HUD off, and auto-hides at `0`.
- **Dual `NATIVE / FG` F3 HUD & RAZDA4A XEN Branding:** separates native FPS from Frame Generation FPS in the overlay and window title.
- **BOM-free `.bat` scripts:** stripped UTF-8 BOM across all launcher and preset batch scripts (including `config.bat`).

### GPU Runtime, CPU & Stability
- **`canonical_placed` SRV/UAV canonicalization:** cut worst-case `heap_buffers` spikes **4.5×** (`136.8 ms` → `30.4 ms`).
- **`DirectSrvCache` + `SrvReadableCache` + `HostList::write_epoch()`:** faster descriptor lookups and cache epoch tracking.
- **Fused AVX2 `Shadow::take` + batched `card_changed_runs`:** faster CPU copy-back dirty scanning with lower parallel thresholds.
- **Lock-free `watch.rs` fast-path:** `PROTECTED.any` fast-path in `title_memory_written` and shared fast-path in `title_memory_allocated`.
- **Texture & Queue fixes:** console texture formats `189`, `190`, `191`; `ResourceMinLODClamp` preservation in `tiles.rs`; `tables_done` tracking on `submit_split`.
- **Community & Upstream integrations:** PR #1 (8 GB VRAM Safe Mode live-budget fit), PR #2 (wave32 water-tile fix), PR #3 (low-4 GiB & crash logging), plus 6 upstream shader correctness fixes.
- **New `Wave 13 FPS` preset (`presets\5_Wave13_FPS_Experimental.bat`):** `VICTORY_THIN_THREADS=6`, `VICTORY_WC_KEEP_STORES=1`, `VICTORY_HEAP_RECHECK=0`, `VICTORY_PIPELINE_WAIT_MS=16`, `VICTORY_LANE_CORE=1`.

## Wave 11 & Earlier Highlights

- **Foliage, trees & props fixed:** eliminated `372–575` forced-`NULL` unaligned raw buffer views/frame in `LIST_VIEWS` + `SW_64KB_D` layout handling.
- **Portable `x86-64-v3` binary:** full AVX2/BMI2/FMA across AMD Zen 2–5 and Intel Haswell–Arrow Lake CPUs.
- **Presentation & Upscaling:** 3-slot RGBA8 `HUDLessColor` capture for FSR 3.1.6 FG, tearing swapchain, native AMD FSR 4.1.2 ML upscaling (FSR 3.1 fallback), `5000 ms` compute wait (character faces fix), RDNA4 crash-shader shield (`240cb516c1af0bc3`), bundled Agility SDK 620 `D3D12Core.dll` for Windows 10.
- **16 GB RAM OOM defense:** bounded preludes, immediate `recycle_landed`, proactive `emergency_reclaim`, dynamic DXGI VRAM budgets (8/12/16/24 GB), and optional NVMe file-backed physical pages (`VICTORY_FILE_PHYSICAL`).

## See Also

- [How to Run, Presets & Linux](running.md)
- [Performance & Benchmarks](performance.md)
- [FAQ, Hardware & Troubleshooting](faq-and-troubleshooting.md)
- [Security, Checksums & Build from Source](security-and-build.md)
