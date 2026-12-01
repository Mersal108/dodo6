@echo off
chcp 65001 >nul
setlocal

REM ============================================================================
REM  RAZDA4A XEN — Main Edition (Stage 3.8 Native & Smooth FG)
REM  Portable x86-64-v3 release build | Win10 Agility SDK 1.620 | 16 GB SAM/RAM
REM  Flags: --no-gui (skip dialog) | --fg (enable FG) | --nofg (pure native)
REM ============================================================================

set "ROOT=%~dp0"
if "%ROOT:~-1%"=="\" set "ROOT=%ROOT:~0,-1%"

set "XEN_FRAMEGEN=0"
set "XEN_SKIP_INTRO=0"
set "XEN_PROFILE=balanced"
if exist "%ROOT%\launcher_prefs.bat" call "%ROOT%\launcher_prefs.bat"

set "SKIP_GUI=0"
:parse_cli
if "%~1"=="" goto cli_done
if /I "%~1"=="--no-gui" set "SKIP_GUI=1"
if /I "%~1"=="--fg" set "XEN_FRAMEGEN=1"
if /I "%~1"=="--nofg" set "XEN_FRAMEGEN=0"
if /I "%~1"=="--main" set "XEN_PROFILE=balanced"
if /I "%~1"=="--safe" set "XEN_PROFILE=safe"
shift
goto parse_cli
:cli_done

if "%SKIP_GUI%"=="0" (
    if exist "%ROOT%\launcher_ui.ps1" (
        powershell -NoProfile -ExecutionPolicy Bypass -STA -File "%ROOT%\launcher_ui.ps1" -PrefsFile "%ROOT%\launcher_prefs.bat" -ConfigFile "%ROOT%\config.bat" -RootDir "%ROOT%"
        if errorlevel 2 exit /b 0
        if exist "%ROOT%\launcher_prefs.bat" call "%ROOT%\launcher_prefs.bat"
    )
)

if not exist "%ROOT%\config.bat" (
    echo [ERROR] config.bat not found next to RAZDA4A XEN.bat!
    pause
    exit /b 1
)
call "%ROOT%\config.bat"

if not exist "%GAME_EXE%" (
    echo ============================================================================
    echo  [!] Executable not found: "%GAME_EXE%"
    echo  Run RAZDA4A XEN.bat without --no-gui to select your .exe via Browse...,
    echo  or edit config.bat and set GAME_DIR and GAME_EXE to your unpacked folder.
    echo ============================================================================
    pause
    exit /b 1
)

if not exist "%ROOT%\cache" mkdir "%ROOT%\cache"
if not exist "%ROOT%\data" mkdir "%ROOT%\data"
if not exist "%ROOT%\logs" mkdir "%ROOT%\logs"

REM Clear any inherited VICTORY_* variables
for /f "delims==" %%V in ('set VICTORY_ 2^>nul') do set "%%V="

set "VICTORY_GAME_DIR=%GAME_DIR%"
set "VICTORY_CACHE_DIR=%ROOT%\cache"
set "VICTORY_DATA_DIR=%ROOT%\data"
set "VICTORY_FIDELITYFX_DIR=%ROOT%\fidelityfx"
set "VICTORY_LOG=warn,victory_gpu::host=info,victory_gpu::pipeline=info,phase2_prof=info,victory_gpu::inplace=info,victory_gpu::port=info,victory_hle::runtime=info,victory_gpu::shadow=info,victory_gpu::land=info"
REM Local: profiler only when profile.on exists (it costs some speed)
if exist "%ROOT%\profile.on" set "VICTORY_PHASE2_PROFILE=1"
REM Local: the new precompiled pipeline decoders stay OFF by default until their
REM picture bugs are fixed (compute: grey/overexposed; graphics: blue triangle grid).
REM precompiled.env (tests) can switch them on again.
set "VICTORY_PRECOMPILED_COMPUTE=0"
set "VICTORY_PRECOMPILED_GRAPHICS=0"
if exist "%ROOT%\debug_layer.on" set "VICTORY_D3D12_DEBUG=1"
if exist "%ROOT%\dump_pipelines.on" set "VICTORY_DUMP_UNKNOWN_PIPELINES=%ROOT%\logs\unknown_pipelines"
if exist "%ROOT%\inplace_probe.on" set "VICTORY_INPLACE_PROBE=1"
if exist "%ROOT%\inplace1.on" set "VICTORY_INPLACE=1"
if exist "%ROOT%\inplace2.on" set "VICTORY_INPLACE=2"
if exist "%ROOT%\port_constants.on" set "VICTORY_PORT_CONSTANTS=1"
if exist "%ROOT%\zerocopy.on" set "VICTORY_POOL_COMMIT=1"
if exist "%ROOT%\zerocopy.on" set "VICTORY_STAGE3_UMA_SECTIONS=1"
REM Local: press A (Enter) on the start screen by itself, even with a controller connected
if exist "%ROOT%\autostart.on" set "VICTORY_KEYS=15:Enter,25:Enter,35:Enter,45:Enter"
if exist "%ROOT%\hybrid.on" set "VICTORY_POOL_COMMIT=1"
if exist "%ROOT%\hybrid.on" set "VICTORY_STAGE3_UMA_SECTIONS=1"
if exist "%ROOT%\hybrid.on" set "VICTORY_UMA_WINDOWS=0"
if exist "%ROOT%\hybrid.on" set "VICTORY_PORT_CONSTANTS=1"
if exist "%ROOT%\profile.on" set "VICTORY_FRAME_CSV=%ROOT%\logs\frames.csv"
set "VICTORY_LOG_FILE=%ROOT%\logs\last_run.log"

REM === GRAPHICS QUALITY & TEXTURE INTEGRITY ===
set "VICTORY_FSR_PC=1"
set "VICTORY_AMBIENT=0.75"
set "VICTORY_AMBIENT_AIR=1.5"
set "VICTORY_AMBIENT_REFLECT=1.0"
set "VICTORY_SCALAR_SPLITS=0"
set "VICTORY_SHOW_AFTER=1"
set "VICTORY_KEEP_SHOWN=2"
set "VICTORY_TEXTURE_AWAY_MS=10000"
set "VICTORY_TEXTURE_NO_WAIT=1"
set "VICTORY_TEXTURE_LOOK_MS=350"
set "VICTORY_SKIP_PIPELINES=240cb516c1af0bc3"

REM === DISPLAY & PACING (Native SUBMIT_FRAMES=2 | Smooth FG SUBMIT_FRAMES=1) ===
set "VICTORY_FIDELITYFX_FRAMEGEN=%XEN_FRAMEGEN%"
set "VICTORY_FRAMEGEN_AHEAD=1"
set "VICTORY_SUBMIT_FRAMES=2"
if "%XEN_FRAMEGEN%"=="1" (
    set "VICTORY_FRAMEGEN_AHEAD=0"
    set "VICTORY_SUBMIT_FRAMES=1"
)
set "VICTORY_FRAMEGEN_EMA=1"
set "VICTORY_FRAMEGEN_HUDLESS=1"
set "VICTORY_ALLOW_TEARING=1"
set "VICTORY_VSYNC=0"
set "VICTORY_FRAME_INTERVAL_MS=0"
set "VICTORY_TITLE_FPS=60"

REM === VERIFIED MAIN ENGINE: 16 GB SAM + SPARSE NVME + VEHICLE COHERENCY + 6-CORE ===
REM Local: 0 = console memory in the pagefile (C: too full for the ~10 GB sparse file)
set "VICTORY_FILE_PHYSICAL=0"
set "VICTORY_STAGING_BAR=1"
set "VICTORY_STAGE3_UNPIN_AFFINITY=1"
set "VICTORY_LANE_CORE=1"
set "VICTORY_HEAP_RECHECK=0"
set "VICTORY_WC_NO_BACK=1"
set "VICTORY_WC_KEEP_STORES=1"
set "VICTORY_WC_NO_BACK_MIN_KB=256"
set "VICTORY_JOIN_PARTS=12"
REM Faces: with THIN=1 character skin went missing (only eyes/teeth); off fixed it in 5/5 runs (2026-12-01)
set "VICTORY_THIN=0"
set "VICTORY_ASYNC_SUBMIT=1"
set "VICTORY_THIN_THREADS=5"
set "VICTORY_LAND_THREADS=2"
set "VICTORY_LAND_SKIP=1"
set "VICTORY_WIDE_BACK=1"
set "VICTORY_WIDE_SPIN=0"
set "VICTORY_HELPER_PRIORITY=1"

REM === ZERO-HITCH PSO CAPS & PIPELINE CACHE ===
set "VICTORY_COMPUTE_WAIT_MS=5000"
set "VICTORY_COMPUTE_LATE_WAIT_MS=400"
set "VICTORY_SCREEN_WAIT_MS=500"
set "VICTORY_PIPELINE_WAIT_MS=200"
set "VICTORY_PIPELINE_FIRST_WAIT_MS=12"
set "VICTORY_PIPELINE_FIRST_CS_MS=20"
set "VICTORY_PIPELINE_WORKERS=2"
set "VICTORY_SCREEN_WORKERS=1"
set "VICTORY_LIBRARY=1"
set "VICTORY_LIBRARY_STORE_LATER=1"
set "VICTORY_LIBRARY_SAVE_S=60"
set "VICTORY_PIPELINE_BOOK=1"

REM === SUBMIT, RELAY & DESCRIPTOR HOOKS ===
set "VICTORY_CARD_STEPS=2"
set "VICTORY_PLACED_ORDER=1"
set "VICTORY_FETCH_CHECK=1"
set "VICTORY_RELAY=2"
set "VICTORY_RELAY_COPY=1"
set "VICTORY_CARD_REHASH_RUNS=1"
set "VICTORY_JOIN_COPIES=1"
set "VICTORY_JOIN_BARRIERS=1"
set "VICTORY_UP_QUEUE=1"
set "VICTORY_INDIRECT_WINDOW=0"
set "VICTORY_INDIRECT_BATCH=1"
set "VICTORY_MAP_THREADS=1"
set "VICTORY_CARD_AWAKE=1"
set "VICTORY_UPLOAD_AHEAD=1"
set "VICTORY_HOLES_ONCE=30"
set "VICTORY_FILE_CACHE=1"
set "VICTORY_CLOSED_PLAN=1"
set "VICTORY_PORT_JOURNAL=1"
set "VICTORY_PORT_GUARD=1"
set "VICTORY_PORT_DESCRIPTORS=1"
set "VICTORY_SWEEP_ASYNC=1"

REM === 16 GB RAM & AUTO-VRAM RESIDENCY ===
set "VICTORY_RESIDENCY=1"
set "VICTORY_SEGMENT_TIGHT=92"
set "VICTORY_WAIT_RESIDENT=textures"
set "VICTORY_SCRATCH_SPARE_MB=128"
set "VICTORY_READ_KEEP_MB=32"
set "VICTORY_STAGING_IDLE_MS=1500"
set "VICTORY_WINDOW_IDLE_MS=2500"
set "VICTORY_KEEP_FREED=0"
set "VICTORY_LIST_IDLE_MOST=512"
set "VICTORY_LIST_IDLE_TRIM_S=60"
set "VICTORY_LATE_WAIT_LISTS=256"
set "VICTORY_BURY_LAG=4"
set "VICTORY_SNAPSHOT_POOL=32"
REM Local RAM test (16 GB RAM + 16 GB VRAM): buffer windows go to VRAM instead
REM of pinned shared system RAM (defaults on this tier: 82%% / 85%% / 2560 MB)
set "VICTORY_CARD_WINDOWS_PERCENT=92"
set "VICTORY_WINDOWS_BAR_PERCENT=92"
set "VICTORY_CARD_WINDOWS_MB=4096"
set "VICTORY_SEND_SPARE_MB=128"

REM === OPTIONAL 8 GB VRAM SAFE PROFILE ===
if /I "%XEN_PROFILE%"=="safe" (
    set "VICTORY_ALLOW_TEARING=0"
    set "VICTORY_VSYNC=1"
    set "VICTORY_SUBMIT_FRAMES=1"
    set "VICTORY_THIN_THREADS=4"
    set "VICTORY_STAGING_BAR=0"
    set "VICTORY_SEGMENT_TIGHT=85"
    set "VICTORY_TEXTURE_KEEP_PERCENT=54"
    set "VICTORY_TEXTURE_ROOM_PERCENT=74"
    set "VICTORY_TEXTURE_STAGE_MB=64"
    set "VICTORY_STAGING_MAX_MB=96"
    set "VICTORY_STAGING_IDLE_MS=1000"
    set "VICTORY_WINDOW_BUDGET_MB=96"
    set "VICTORY_WINDOW_IDLE_MS=2000"
    set "VICTORY_SEND_SPARE_MB=24"
    set "VICTORY_SCRATCH_SPARE_MB=32"
    set "VICTORY_READ_KEEP_MB=16"
    set "VICTORY_CARD_BUFFERS_MIN_KB=128"
    set "VICTORY_CARD_BUFFERS_MB=768"
    set "VICTORY_CARD_ROOM_FOR_TARGETS_MB=1536"
    set "VICTORY_LIST_IDLE_MOST=128"
    set "VICTORY_LIST_IDLE_TRIM_S=30"
    set "VICTORY_LATE_WAIT_LISTS=128"
    set "VICTORY_SNAPSHOT_POOL=24"
)

if "%XEN_SKIP_INTRO%"=="1" set "VICTORY_SKIP_INTRO=1"

REM === PC CONTROLS & PERF OVERLAY ===
set "VICTORY_KBM_PC=1"
set "VICTORY_PANEL=1"
set "VICTORY_PANEL_POS=top-right"

set "FG_LABEL=OFF (Pure Native)"
if "%XEN_FRAMEGEN%"=="1" set "FG_LABEL=ON (FSR 3.1.6 HUDLess 2x)"

echo ============================================================================
echo  RAZDA4A XEN — Main Edition (Stage 3.8)
echo  Profile: %XEN_PROFILE% ^| Frame Generation: %FG_LABEL%
echo  Controls: F2 or ~ = toggle mouse-look ^| F3 = toggle FPS HUD
echo ============================================================================
pushd "%ROOT%"
if exist "%ROOT%\precompiled.env" for /f "usebackq tokens=1,* delims==" %%A in ("%ROOT%\precompiled.env") do set "%%A=%%B"
start "" /WAIT /B /ABOVENORMAL "%ROOT%\RAZDA4A_XEN.exe" run --console series-s "%GAME_EXE%" --execute
REM Keep every play session's log (last_run.log is overwritten by the next run)
for /f %%T in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do copy /y "%ROOT%\logs\last_run.log" "%ROOT%\logs\play_%%T.log" >nul
popd
pause
