**English** · [Русский](../ru/running.md)

# How to Run, Presets & Linux (Wave 15)

[Back to README](../../README.md)

No game files are included in this repository. Always start the game through the RAZDA4A XEN launcher or one of the `presets\*.bat` scripts — never double-click your game `.exe` directly (Windows will complain about missing console DLLs that only the runtime supplies).

## Windows Launchers

| Launcher | Requirements | Features |
|---|---|---|
| **`RAZDA4A XEN Launcher.exe`** *(recommended)* | [.NET 8 Desktop Runtime](https://dotnet.microsoft.com/en-us/download/dotnet/8.0) | First-Run Wizard, hardware & Smart App Control detection, Wave 15 badge + SHA-256 verification, live Customizer, **Skip Intro** toggle, Warm Shaders, Save Backup/Restore, Pagefile helper, sanitized Bug Report zip |
| **`RAZDA4A XEN.bat`** *(fallback)* | None (built-in PowerShell) | Classic GUI launcher (`launcher_ui.ps1`), profile selector, Frame Generation toggle, Skip Intro checkbox, Warm Shaders & Export Logs |
| **`RAZDA4A XEN.bat --no-gui`** | `config.bat` configured | Headless CLI mode for third-party frontends |

Keep the entire extracted archive together (`D3D12\`, `fidelityfx\`, `presets\`, `RAZDA4A_XEN.exe`, `RAZDA4A XEN Launcher.exe`).

## Step-by-Step (Windows)

1. Extract `main.zip` to a fast SSD path (e.g. `D:\RAZDA4A-XEN\`).
2. On 16 GB RAM PCs, make sure your SSD pagefile is at least 24–32 GB (run `pagefile_16gb_ram.ps1` once as Administrator if needed).
3. Start **`RAZDA4A XEN Launcher.exe`** (or **`RAZDA4A XEN.bat`**) and select your unpacked **`your_executable.exe`** (saved automatically in `config.bat`).
4. Run your first session briefly, close it, then click **Warm Shaders** (or run `warm_shaders.bat`) once to pre-compile encountered shader pipelines across 6 workers.
5. Keep **Main** selected (Pure Native by default, or check **Frame Generation** for smooth 2x), optionally enable **Skip Startup Intro** (`VICTORY_SKIP_INTRO=1`), and click **Launch** — or launch directly in one click via `presets\1_Main_Native_Zero_Latency.bat` / `presets\2_Main_FrameGen_2x_Smooth.bat`.

**Controls:** **`F2`** or **`~`** toggles mouse-look (`Esc` releases cursor), **`F3`** toggles the dual `NATIVE / FG` FPS HUD.

## Profiles & Presets

| File | Profile | Best For |
|---|---|---|
| `RAZDA4A XEN Launcher.exe` / `RAZDA4A XEN.bat` | **Main — 12–16+ GB VRAM** (default) | Verified Wave 15 Stage 3.8+ configuration (Pure Native by default; check Frame Generation for smooth 2x) |
| `presets\1_Main_Native_Zero_Latency.bat` | **Main Native (No FG)** | One-click pure native rendering, lowest latency (`SUBMIT_FRAMES=2`, `THIN_THREADS=5`, 16 GB SAM) |
| `presets\2_Main_FrameGen_2x_Smooth.bat` | **Main FrameGen 2x** | One-click FSR 3.1.6 HUDLess Frame Generation with EMA host pacing (`SUBMIT_FRAMES=1`) |
| `presets\4_Safe_Mode_8GB_12GB_VRAM.bat` | **Safe Mode (8–12 GB)** | 8 GB VRAM GPUs (`54%` keep / `74%` room / `768 MB` card buffers, FG OFF, VSync ON) |

### Helper Utilities

- `warm_shaders.bat` — pre-compiles recorded shader pipelines (`--used --jobs 6`).
- `collect_logs.bat` — creates a sanitized `logs\bug_report_*.txt` (personal paths stripped) for GitHub Issues.
- `pagefile_16gb_ram.ps1` — configures a 24–32 GB SSD pagefile for 16 GB RAM machines.
- `backup_saves.bat` — backs up your `data\` folder.

## Linux (Proton / Wine / VKD3D-Proton)

1. Install **Proton Experimental / GE-Proton** (via `umu-run`, Steam, or Lutris) with **Mesa RADV** on an AMD RDNA2+ GPU.
2. Run `launch_linux_proton.sh` — it automatically sets `WINEDLLOVERRIDES="d3d12,d3d12core=n"` so the bundled Windows 10 `D3D12Core.dll` does not shadow `vkd3d-proton`:

```bash
chmod +x launch_linux_proton.sh
GAME_DIR="/path/to/unpacked" \
GAME_EXE="/path/to/unpacked/your_executable.exe" \
RUNNER="umu-run" \
XEN_PROFILE="safe" \
XEN_FRAMEGEN="0" \
./launch_linux_proton.sh
```

Logs are written to `logs/last_run.log`. Use `XEN_PROFILE=balanced` on 12–16+ GB VRAM GPUs.

## See Also

- [Performance & Benchmarks](performance.md)
- [FAQ, Hardware & Troubleshooting](faq-and-troubleshooting.md)
- [Technical Changelog](changelog.md)
- [Security, Checksums & Build from Source](security-and-build.md)
