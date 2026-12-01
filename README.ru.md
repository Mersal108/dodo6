<p align="center">
  <span style="font-size:64px">🦋</span>
</p>

<h1 align="center">RAZDA4A XEN</h1>

<p align="center">
  Open-source Direct3D 12 рантайм и GUI-лаунчер для AMD RDNA2+.<br>
  <b>Wave 15</b> · <b>13–20 native / 26–40 FG</b> (Ryzen 5 5600 + 16 GB SAM, в движении) · <b>~31 native / 62–63 FG</b> (Ryzen 7 7800X3D)
</p>

<p align="center">
  <img alt="Релиз: Wave 15" src="https://img.shields.io/badge/release-Wave%2015-2ea44f">
  <a href="https://github.com/crossducking/RAZDA4A-XEN/archive/refs/heads/main.zip"><img alt="Скачать main ZIP" src="https://img.shields.io/badge/download-main%20ZIP-0969da"></a>
  <a href="https://github.com/crossducking/RAZDA4A-XEN/tree/release/stage38-main"><img alt="Исходники в release/stage38-main" src="https://img.shields.io/badge/source-stage38--main-6f42c1"></a>
  <a href="LICENSE"><img alt="Лицензия GPL-3.0-or-later" src="https://img.shields.io/badge/license-GPL--3.0--or--later-blue"></a>
</p>

<p align="center">
  <a href="README.md">English</a> · <b>Русский</b>
</p>

## О проекте и какую ветку брать (`main` vs `release/stage38-main`)

**RAZDA4A XEN** — open-source слой совместимости Direct3D 12 и удобный лаунчер, заточенный под **6-ядерные CPU, 16 ГБ ОЗУ и видеокарты AMD RDNA2/3/4 (8–16 ГБ VRAM)** на Windows 10/11 и Linux (Proton). Файлов игры в репозитории **нет** — нужна своя копия.

- **`main` (вы здесь) — готовая сборка для игроков:** уже собранный актуальный рантайм (`RAZDA4A_XEN.exe`), тёмный GUI-лаунчер (`RAZDA4A XEN Launcher.exe`), все нужные DLL и только рабочие пресеты. Скачал ZIP, распаковал и запускаешь.
- **[`release/stage38-main`](https://github.com/crossducking/RAZDA4A-XEN/tree/release/stage38-main) и [`dev`](https://github.com/crossducking/RAZDA4A-XEN/tree/dev) — 100% полные исходники:** весь актуальный код рантайма Wave 15 на Rust, исходники `.NET 8 WPF` лаунчера, телеметрия и тесты. Не доверяете готовым `.exe` или хотите собирать сами — берите `release/stage38-main` и компилируйте с нуля, без обид.

## Инструкция по запуску (Быстрый старт)

1. Скачайте [**`main.zip`**](https://github.com/crossducking/RAZDA4A-XEN/archive/refs/heads/main.zip) и распакуйте папку целиком на SSD (не вытаскивайте файлы по отдельности — папки `D3D12\`, `fidelityfx\` и `presets\` должны лежать рядом).
2. Запустите **`RAZDA4A XEN Launcher.exe`** *(требует [.NET 8 Desktop Runtime](https://dotnet.microsoft.com/en-us/download/dotnet/8.0))* **или** **`RAZDA4A XEN.bat`** *(работает из коробки без доп. установок)* — либо сразу один из готовых `.bat`-пресетов (`presets\1_Main_Native_Zero_Latency.bat` — чистый натив, `presets\2_Main_FrameGen_2x_Smooth.bat` — плавный 2x FG). **Не** запускайте `.exe` игры напрямую.
3. Укажите в лаунчере свой распакованный `.exe` игры → после первого короткого запуска один раз нажмите **Warm Shaders** (`warm_shaders.bat`) → оставьте основной профиль **Main** (чистый натив по умолчанию или галка **Frame Generation** для плавного 2x) → нажмите **Launch**.

Управление в игре: **`F2`** или **`~`** — обзор мышью (`Esc` отпускает курсор), **`F3`** — двойной оверлей `NATIVE / FG`. Подробнее о пресетах и Linux/Proton: [Как запускать](docs/ru/running.md).

## Что нового в Wave 15

- **Устранена утечка пула upload-буферов (`-95.8%` медианного времени аллокаций WDDM):** исправлен порядок возврата upload-буферов при закрытии списков и добавлены тёплые пороги пулов на 16 ГБ ОЗУ — медиана ядерных аллокаций упала с `16.3 мс` до `0.7 мс` за кадр, а пиковые фризы при стриминге сократились вдвое.
- **Шаблонное кэширование дескрипторов и батчинг копий:** 128-битный контентный ключ таблиц, переиспользование шаблонов SRV между draw-вызовами с разными константными буферами и групповое копирование дескрипторов сняли лишнюю нагрузку с потоков записи (`-55%..78%` затрат на зеркалирование таблиц) при `0.00 мс` блокировок на шейдерах.
- **Быстрее стриминг мира, GPU Compute RDNA 4 и звук:** групповой маппинг физических страниц (`-84%` вызовов ремапа, на `6–12 с` быстрее вход в мир), полноскоростной ARX-хэш сравнения страниц на GPU и `O(1)` табличный декодер аудио разгружают 6-ядерные процессоры.
- **Чистый лаунчер и встроенная 120-колоночная телеметрия:** единый проверенный профиль **Main** из коробки (чистый натив или 2x FrameGen в один клик), 100% целостность машин и текстур плюс опциональная по-кадровая телеметрия.

### Подтверждённые замеры (Нативный FPS отдельно от Frame Gen)

| Стенд | Нативный FPS (FG выкл.) | Отображаемый FPS (FSR FG 2x) | Примечание |
|---|---:|---:|---|
| **Ryzen 5 5600 + RX 9060 XT 16 ГБ** (16 ГБ RAM, SAM) | **12.9–20** | **26–40** | Активное движение и открытый мир (`Main`) |
| **Ryzen 7 7800X3D + RX 9060 XT 16 ГБ** | **~31** | **62–63** | Эталонный 8-ядерный X3D |
| **Ryzen 5 5500X3D + RX 7600 8 ГБ** | **12.7** | **24.86** | Safe Mode (`presets\4_*`) |

Frame Generation удваивает только отображаемые кадры; нативный FPS не меняется. Полные таблицы по волнам: [Замеры](docs/ru/performance.md).

## Требования

- **GPU:** AMD RDNA2 / RDNA3 / RDNA4 (RX 6000 / 7000 / 9000, DX12 Ultimate + Mesh Shaders). NVIDIA, Intel Arc, RDNA1 и карты ≤4 ГБ здесь **не** поддерживаются *(форк сообщества для NVIDIA: [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA))*.
- **CPU:** любой `x86-64-v3` процессор (AMD Zen 2–5 или Intel Haswell–Arrow Lake).
- **Память и диск:** 16 ГБ ОЗУ + NVMe/SATA SSD (HDD не поддерживается; при нехватке commit запустите `pagefile_16gb_ram.ps1`).
- **ОС:** Windows 10 / 11 или Linux через Proton / VKD3D-Proton.

> Windows Defender может ложно ругаться на неподписанные ZIP-архивы с GitHub. Всегда сверяйте контрольные суммы по [`SHA256SUMS.txt`](SHA256SUMS.txt) или собирайте сами из [`release/stage38-main`](https://github.com/crossducking/RAZDA4A-XEN/tree/release/stage38-main).

## Подробная документация

- [Как запускать, пресеты и Linux](docs/ru/running.md)
- [Замеры и таблицы производительности](docs/ru/performance.md)
- [FAQ, совместимость железа и решение проблем](docs/ru/faq-and-troubleshooting.md)
- [Технический список изменений (Wave 15 и история)](docs/ru/changelog.md)
- [Безопасность, контрольные суммы и сборка из исходников](docs/ru/security-and-build.md)

## Благодарности и лицензия

Производный проект от [VIctory](https://github.com/Marvisak/VIctory) (Marvisak) под лицензией **GPL-3.0-or-later** ([LICENSE](LICENSE)). Вклад сообщества: `nathanbzrr` (Safe Mode для 8 ГБ), авторы PR сообщества и [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA).
