[English](../en/security-and-build.md) · **Русский**

# Безопасность, контрольные суммы и сборка из исходников

[Назад к README](../../README.ru.md)

## Ложные срабатывания антивируса и проверка хешей

Браузеры и Windows Defender ML регулярно ругаются на неподписанные GitHub-архивы с `.exe`, `.bat` и `.ps1` (часто как `Trojan:Script/Wacatac.H!ml`). **Не верьте неподписанным бинарям на слово** — сверяйте каждый `.exe` и `.dll` по [`SHA256SUMS.txt`](../../SHA256SUMS.txt) (или кнопкой **Verify SHA-256** прямо в лаунчере), либо собирайте всё с нуля из открытой ветки [`dev`](https://github.com/crossducking/RAZDA4A-XEN/tree/dev).

```powershell
# Проверка хешей скачанных бинарей по SHA256SUMS.txt
Get-FileHash .\RAZDA4A_XEN.exe, '.\RAZDA4A XEN Launcher.exe' -Algorithm SHA256
Get-Content .\SHA256SUMS.txt
```

Все актуальные контрольные суммы всегда хранятся в одном файле [`SHA256SUMS.txt`](../../SHA256SUMS.txt), а метаданные релиза — в [`WAVE.json`](../../WAVE.json).

## Собрать всё самостоятельно (`release/stage38-main` / `dev`)

Полные исходники актуального Rust-рантайма Wave 15 и `.NET 8 WPF` лаунчера лежат в ветке [`release/stage38-main`](https://github.com/crossducking/RAZDA4A-XEN/tree/release/stage38-main) (и [`dev`](https://github.com/crossducking/RAZDA4A-XEN/tree/dev)):

```powershell
git clone --branch release/stage38-main https://github.com/crossducking/RAZDA4A-XEN.git
cd RAZDA4A-XEN

# 1. Рантайм (Rust MSVC)
cargo xtask agility
$env:RUSTFLAGS = "-C target-cpu=x86-64-v3"
cargo build --release --locked --bin victory

# 2. GUI-лаунчер (.NET 8 SDK, опционально — RAZDA4A XEN.bat работает и без него)
dotnet publish tools\launcher\Razda4aXen.Launcher.csproj -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true
```

Подробная инструкция по сборке, запуску, тестам и телеметрии — в [README ветки `release/stage38-main`](https://github.com/crossducking/RAZDA4A-XEN/tree/release/stage38-main).

## Ветки и лицензия

- **`main`** — готовая релизная сборка (рантайм, лаунчер, DLL, пресеты, хеши, документация для игроков).
- **`release/stage38-main`** — актуальная ветка исходников текущего релиза Wave 15.
- **`dev`** — ветка R&D-разработки, проверок `xtask`, CI и инженерной документации.

Производный проект от [VIctory](https://github.com/Marvisak/VIctory) (Marvisak) под лицензией **GPL-3.0-or-later** ([LICENSE](../../LICENSE)).

## Смотрите также

- [Как запускать, пресеты и Linux](running.md)
- [Замеры производительности](performance.md)
- [FAQ, совместимость железа и решение проблем](faq-and-troubleshooting.md)
- [Технический список изменений](changelog.md)
