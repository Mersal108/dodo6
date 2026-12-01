[English](../en/running.md) · **Русский**

# Как запускать, пресеты и Linux (Wave 15)

[Назад к README](../../README.ru.md)

Файлов игры в репозитории нет. Всегда запускайте игру только через лаунчер RAZDA4A XEN или один из скриптов `presets\*.bat` — не кликайте напрямую по игровому `.exe` (Windows потребует консольные DLL, которые подставляет только рантайм).

## Лаунчеры под Windows

| Лаунчер | Требования | Возможности |
|---|---|---|
| **`RAZDA4A XEN Launcher.exe`** *(рекомендуется)* | [.NET 8 Desktop Runtime](https://dotnet.microsoft.com/en-us/download/dotnet/8.0) | Мастер первого запуска, детект GPU / VRAM / Smart App Control, бейдж Wave 15 + проверка SHA-256, живой кастомайзер, галка **Skip Intro**, Warm Shaders, бэкап сейвов, помощник pagefile, очищенный ZIP баг-репорта |
| **`RAZDA4A XEN.bat`** *(резервный)* | Нет (встроенный PowerShell) | Классическое окно (`launcher_ui.ps1`), выбор профиля, тумблер Frame Generation, галка Skip Intro, Warm Shaders и Export Logs |
| **`RAZDA4A XEN.bat --no-gui`** | Настроенный `config.bat` | Запуск без окна для сторонних лаунчеров |

Храните всю распакованную папку целиком (`D3D12\`, `fidelityfx\`, `presets\`, `RAZDA4A_XEN.exe`, `RAZDA4A XEN Launcher.exe`).

## Пошаговый запуск (Windows)

1. Распакуйте `main.zip` на быстрый SSD (например, `D:\RAZDA4A-XEN\`).
2. На системах с 16 ГБ ОЗУ убедитесь, что файл подкачки на SSD задан не менее 24–32 ГБ (при необходимости один раз запустите `pagefile_16gb_ram.ps1` от имени администратора).
3. Запустите **`RAZDA4A XEN Launcher.exe`** (или **`RAZDA4A XEN.bat`**) и укажите ваш распакованный **`ваш_запускной_файл.exe`** (путь автоматически сохранится в `config.bat`).
4. После первого короткого запуска закройте игру и один раз нажмите **Warm Shaders** (или запустите `warm_shaders.bat`), чтобы предкомпилировать встреченные шейдеры в 6 потоков.
5. Оставьте профиль **Main** (по умолчанию чистый натив, либо включите **Frame Generation** для плавного 2x), при желании отметьте **Skip Startup Intro** (`VICTORY_SKIP_INTRO=1`) и нажмите **Launch** — либо запускайте игру в один клик напрямую через `presets\1_Main_Native_Zero_Latency.bat` / `presets\2_Main_FrameGen_2x_Smooth.bat`.

**Управление:** **`F2`** или **`~`** — обзор мышью (`Esc` освобождает курсор), **`F3`** — двойной оверлей `NATIVE / FG`.

## Профили и пресеты

| Файл | Профиль | Для чего нужен |
|---|---|---|
| `RAZDA4A XEN Launcher.exe` / `RAZDA4A XEN.bat` | **Main — 12–16+ ГБ VRAM** (по умолчанию) | Актуальный боевой конфиг Wave 15 Stage 3.8+ (по умолчанию чистый натив; галка Frame Generation включает плавный 2x) |
| `presets\1_Main_Native_Zero_Latency.bat` | **Main Native (No FG)** | Запуск чистого натива в один клик (`SUBMIT_FRAMES=2`, `THIN_THREADS=5`, 16 ГБ SAM) |
| `presets\2_Main_FrameGen_2x_Smooth.bat` | **Main FrameGen 2x** | Запуск с FSR 3.1.6 HUDLess Frame Generation и EMA-таймингом (`SUBMIT_FRAMES=1`) |
| `presets\4_Safe_Mode_8GB_12GB_VRAM.bat` | **Safe Mode (8–12 ГБ)** | Видеокарты на 8 ГБ VRAM (`54%` keep / `74%` room / `768 МБ` буферы, FG выкл., VSync вкл.) |

### Вспомогательные скрипты

- `warm_shaders.bat` — предкомпиляция встреченных шейдеров (`--used --jobs 6`).
- `collect_logs.bat` — создаёт очищенный от личных путей `logs\bug_report_*.txt` для GitHub Issues.
- `pagefile_16gb_ram.ps1` — настраивает файл подкачки 24–32 ГБ на SSD для систем с 16 ГБ ОЗУ.
- `backup_saves.bat` — резервная копия папки `data\`.

## Linux (Proton / Wine / VKD3D-Proton)

1. Установите **Proton Experimental / GE-Proton** (через `umu-run`, Steam или Lutris) и **Mesa RADV** на видеокарте AMD RDNA2+.
2. Запустите `launch_linux_proton.sh` — скрипт сам выставляет `WINEDLLOVERRIDES="d3d12,d3d12core=n"`, чтобы встроенный Windows 10 `D3D12Core.dll` не перекрывал `vkd3d-proton`:

```bash
chmod +x launch_linux_proton.sh
GAME_DIR="/path/to/unpacked" \
GAME_EXE="/path/to/unpacked/your_executable.exe" \
RUNNER="umu-run" \
XEN_PROFILE="safe" \
XEN_FRAMEGEN="0" \
./launch_linux_proton.sh
```

Лог пишется в `logs/last_run.log`. На картах 12–16+ ГБ VRAM используйте `XEN_PROFILE=balanced`.

## Смотрите также

- [Замеры производительности](performance.md)
- [FAQ, совместимость железа и решение проблем](faq-and-troubleshooting.md)
- [Технический список изменений](changelog.md)
- [Безопасность, контрольные суммы и сборка из исходников](security-and-build.md)
