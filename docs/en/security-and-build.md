**English** · [Русский](../ru/security-and-build.md)

# Security, Checksums & Building from Source

[Back to README](../../README.md)

## Antivirus False Positives & Verification

Browsers and Windows Defender ML routinely flag unsigned GitHub ZIPs containing `.exe`, `.bat`, and `.ps1` files (often as `Trojan:Script/Wacatac.H!ml`). **Never trust unsigned binaries blindly** — either verify every binary and DLL against [`SHA256SUMS.txt`](../../SHA256SUMS.txt) (or click **Verify SHA-256** inside the launcher), or compile everything yourself from the open-source [`dev`](https://github.com/crossducking/RAZDA4A-XEN/tree/dev) branch.

```powershell
# Verify downloaded binaries against SHA256SUMS.txt
Get-FileHash .\RAZDA4A_XEN.exe, '.\RAZDA4A XEN Launcher.exe' -Algorithm SHA256
Get-Content .\SHA256SUMS.txt
```

All current release hashes live in one canonical file: [`SHA256SUMS.txt`](../../SHA256SUMS.txt). Release metadata lives in [`WAVE.json`](../../WAVE.json).

## Build Everything Yourself (`release/stage38-main` / `dev`)

Full source code for both the active Wave 15 Rust D3D12 runtime and the `.NET 8 WPF` launcher lives on [`release/stage38-main`](https://github.com/crossducking/RAZDA4A-XEN/tree/release/stage38-main) (and [`dev`](https://github.com/crossducking/RAZDA4A-XEN/tree/dev)):

```powershell
git clone --branch release/stage38-main https://github.com/crossducking/RAZDA4A-XEN.git
cd RAZDA4A-XEN

# 1. Runtime (Rust MSVC toolchain)
cargo xtask agility
$env:RUSTFLAGS = "-C target-cpu=x86-64-v3"
cargo build --release --locked --bin victory

# 2. GUI Launcher (.NET 8 SDK, optional — RAZDA4A XEN.bat works without it)
dotnet publish tools\launcher\Razda4aXen.Launcher.csproj -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true
```

See the [`release/stage38-main` README](https://github.com/crossducking/RAZDA4A-XEN/tree/release/stage38-main) for full build, launch, test, and telemetry instructions.

## Branches & License

- **`main`** — prebuilt release bundle (runtime, launcher, DLLs, presets, checksums, end-user docs).
- **`release/stage38-main`** — active Wave 15 release source tree backing `main`.
- **`dev`** — ongoing R&D source tree, `xtask` checks, CI, and engineering docs.

Derived from [VIctory](https://github.com/Marvisak/VIctory) by Marvisak under **GPL-3.0-or-later** ([LICENSE](../../LICENSE)).

## See Also

- [How to Run, Presets & Linux](running.md)
- [Performance & Benchmarks](performance.md)
- [FAQ, Hardware & Troubleshooting](faq-and-troubleshooting.md)
- [Technical Changelog](changelog.md)
