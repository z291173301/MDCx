@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul
title TRAWL - Cloudflare Bypass

echo ========================================
echo   TRAWL - Cloudflare Bypass Service
echo   Windows Portable Edition
echo ========================================
echo.

cd /d "%~dp0"

rem Mode switch: --check-cache only verifies that the bundled Camoufox offline
rem cache resolves to a usable browser build and then exits. It starts no
rem service, so the packaging workflow can run it against the finished
rem package as an end-to-end gate (exit code 0 = pass).
set "SELF_TEST=0"
if /i "%~1"=="--check-cache" set "SELF_TEST=1"

rem ------------------------------------------------------------------
rem Bundled Camoufox offline cache (camoufox 0.5+ multi-version layout):
rem   .cache\camoufox\browsers\<repo>\<version>\camoufox.exe
rem   .cache\camoufox\config.json  {"active_version":"browsers/<repo>/<version>"}
rem   .cache\camoufox\geoip\mmdb\*.mmdb  GeoIP database
rem   .cache\camoufox\fpgen\              fingerprint model
rem
rem IMPORTANT: in cmd, a * inside if exist / for /d matches within one path
rem component and never crosses a separator, so "browsers\*\*\camoufox.exe"
rem can never match ( ** is just * ). The browser build was in the package all
rem along, yet the preflight called the cache incomplete and refused to
rem start. Enumerate the two directory levels explicitly instead.
rem ------------------------------------------------------------------
set "CAMOUFOX_CACHE_ROOT=%~dp0.cache\camoufox"
set "CAMOUFOX_BUILD_DIR="
set "CAMOUFOX_BROWSER_EXE="
for /d %%D in ("%CAMOUFOX_CACHE_ROOT%\browsers\*") do (
    for /d %%E in ("%%~fD\*") do (
        if exist "%%~fE\camoufox.exe" (
            set "CAMOUFOX_BUILD_DIR=%%~fE"
            set "CAMOUFOX_BROWSER_EXE=%%~fE\camoufox.exe"
        )
    )
)
rem Legacy flat layout (camoufox < 0.5): the browser files sit in the cache root.
if not defined CAMOUFOX_BUILD_DIR if exist "%CAMOUFOX_CACHE_ROOT%\camoufox.exe" (
    set "CAMOUFOX_BUILD_DIR=%CAMOUFOX_CACHE_ROOT%"
    set "CAMOUFOX_BROWSER_EXE=%CAMOUFOX_CACHE_ROOT%\camoufox.exe"
)

rem Seed dir: trawl copies it into camoufox's real INSTALL_DIR on startup
rem (pool.ts prepareBundledCache), so the first launch stays offline instead
rem of downloading a 663MB browser inside the launch window.
if exist "%CAMOUFOX_CACHE_ROOT%" (
    set "TRAWL_CAMOUFOX_CACHE_SEED_DIR=%CAMOUFOX_CACHE_ROOT%"
    echo [INFO] 检测到内置 Camoufox 离线缓存，启动时将播种到用户缓存目录
)

rem Keep the bundled GeoIP DB from being re-downloaded online once its build
rem date goes stale (the re-download runs inside the 90s launch window and
rem stalls startup).
set CAMOUFOX_GEOIP_AUTO_UPDATE=0

rem Do NOT set CAMOUFOX_INSTALL_DIR here.
rem trawl uses it to decide which OS fingerprints the bundled fonts support:
rem the Win32 profile survives only when fonts\W (or fonts\windows) exists
rem under it (packages/browser/src/fingerprint.ts). The camoufox npm
rem multi-version layout keeps every OS font flat in
rem browsers\<repo>\<version>\fonts\ - there is no fonts\W subdirectory - so
rem pointing this variable at the bundle makes trawl believe no Windows fonts
rem exist and narrows the fingerprint pool down to the Linux profile only,
rem defeating the "every browser spoofs a different OS" design (pool.ts
rem derives the camoufox `os` from the fingerprint it drew). Upstream
rem unmanaged camoufox installs leave this variable unset for the same
rem reason, and the npm library resolves its own install dir
rem (LOCALAPPDATA\camoufox\camoufox\Cache) no matter what we put here.
rem The bundled cache only needs to be handed over as the seed dir above.

rem Self-test mode: the bundled cache must be complete and usable.
rem cmd quirk worth knowing: an "exit /b N" that is not the last statement of
rem its enclosing block loses its exit code - cmd defers the exit until that
rem block ends and resets the errorlevel on the way. Every failure path below
rem therefore keeps "exit /b" as the final statement of its own block.
set "SELF_TEST_ERR="
if "%SELF_TEST%"=="1" (
    if not defined CAMOUFOX_BROWSER_EXE set "SELF_TEST_ERR=no browser build under browsers"
    if not exist "%CAMOUFOX_CACHE_ROOT%\geoip\mmdb\*.mmdb" set "SELF_TEST_ERR=missing GeoIP database geoip\mmdb\*.mmdb"
    if not exist "%CAMOUFOX_CACHE_ROOT%\fpgen\values.dat" set "SELF_TEST_ERR=missing fingerprint model fpgen\values.dat"
)
if "%SELF_TEST%"=="1" if defined SELF_TEST_ERR (
    echo [CHECK] FAIL: %SELF_TEST_ERR%
    exit /b 1
)
if "%SELF_TEST%"=="1" (
    echo [CHECK] PASS: %CAMOUFOX_BROWSER_EXE%
    exit /b 0
)

rem Preflight: a missing browser build means the zip was not extracted in
rem full. Fail fast with a clear message instead of letting pool init time
rem out after 90s of online downloading.
if defined TRAWL_CAMOUFOX_CACHE_SEED_DIR if not defined CAMOUFOX_BROWSER_EXE (
    echo [ERROR] 内置 Camoufox 缓存不完整: %TRAWL_CAMOUFOX_CACHE_SEED_DIR%
    echo [ERROR] 缺少浏览器构建（browsers\^<repo^>\^<version^>\camoufox.exe）
    echo [ERROR] 请重新完整解压便携包；或删除 .cache\camoufox 目录后由 trawl 在线下载
    pause
    exit /b 1
)

rem ------------------------------------------------------------------
rem Pre-seed the bundled cache into camoufox's real install dir
rem (LOCALAPPDATA\camoufox\camoufox\Cache) before trawl starts.
rem trawl seeds it too (pool.ts prepareBundledCache), but that copy runs
rem inside trawl's browser-launch deadline (pool.ts LAUNCH_TIMEOUT_MS =
rem 90s): while 2.8GB are being written the disk is saturated, Firefox
rem sometimes cannot get the IO it needs and dies with exit code 5, and
rem the copy alone can eat most of the 90s budget. Seeding here first
rem turns trawl's own seeding into a no-op. Skipped when the target
rem already holds a browser build, so later starts cost nothing.
rem ------------------------------------------------------------------
set "CAMOUFOX_CACHE_TARGET=%LOCALAPPDATA%\camoufox\camoufox\Cache"
if exist "%CAMOUFOX_CACHE_ROOT%\browsers" if not exist "%CAMOUFOX_CACHE_TARGET%\browsers" (
    echo [INFO] 首次启动：正在把内置 Camoufox 缓存播种到用户缓存目录（约 2.8GB，请稍候）...
    if not exist "%CAMOUFOX_CACHE_TARGET%" mkdir "%CAMOUFOX_CACHE_TARGET%" >nul 2>&1
    robocopy "%CAMOUFOX_CACHE_ROOT%" "%CAMOUFOX_CACHE_TARGET%" /E /NFL /NDL /NJH /NJS /NP /R:1 /W:1 >nul
    rem robocopy exit codes below 8 are success (including "files copied");
    rem 8 and above mean a real failure
    if errorlevel 8 (
        echo [WARN] 缓存预播种失败（robocopy 退出码 !errorlevel!），改由 trawl 自行播种
    ) else (
        echo [INFO] 内置 Camoufox 缓存播种完成
    )
)

rem locate bun: support both bun\bun.exe and bun\bun-windows-x64\bun.exe layouts
set "BUN_EXE="
if exist "bun\bun.exe" (
    set "BUN_EXE=bun\bun.exe"
) else (
    for /d %%D in ("bun\bun-windows-*") do (
        if exist "%%D\bun.exe" set "BUN_EXE=%%D\bun.exe"
    )
)
if not defined BUN_EXE (
    echo [ERROR] 未找到 Bun，请先运行 download-bun.bat
    pause
    exit /b 1
)
echo [INFO] Bun: %BUN_EXE%

rem pick source: prefer bundled source at package root (patched at pack time, deps ready, fully offline);
rem src clone is only a fallback when root has no source (bare-script deploy), avoids first-run network hard dependency + version drift
set "SRC_DIR="
if exist "apps\api\src\index.ts" (
    set "SRC_DIR=."
    echo [INFO] 使用便携包自带源码
) else if exist "src\apps\api\src\index.ts" (
    set "SRC_DIR=src"
    echo [INFO] 使用 src\ 目录源码
) else (
    echo [INFO] 未发现源码，正在克隆上游仓库到 src\ ...
    rem 先确认 git 存在：缺失时给出准确指引，而不是笼统的「克隆失败请检查网络」
    where git >nul 2>&1 || goto :NoGit
    git clone --depth 1 https://github.com/germondai/trawl.git src
    if errorlevel 1 (
        echo [ERROR] 克隆失败，请检查网络连接
        pause
        exit /b 1
    )
    set "SRC_DIR=src"
)

rem apply MDCx compat patch only for the src clone copy (raises Tier3/4 page-load timeout for challenge stability)
rem bundled root source was patched at pack time, skip
rem The .patch file is hand-written for one upstream layout; when trawl refactors its tier code
rem (v1.8.0 moved the goto logic out of 3.ts/4.ts into tiers/browser.ts) it no longer applies, so
rem trawl-apply-patch.ps1 falls back to a rule-based rewrite of the tier sources. Best effort only:
rem an unpatched trawl still runs, so this must never abort startup.
if "%SRC_DIR%"=="src" (
    if exist "trawl-apply-patch.ps1" (
        echo [INFO] 正在应用 TRAWL goto 超时补丁...
        powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0trawl-apply-patch.ps1" -SrcDir "%~dp0src" -PatchFile "%~dp0trawl-goto-timeout.patch"
    ) else (
        echo [INFO] 未找到补丁应用脚本，跳过补丁
    )
)

rem verify/install deps inside the chosen source dir; bun installs per cwd package.json/bun.lock
rem wrong dir = not installed. Skip when node_modules already present (zip ships complete deps).
if exist "%SRC_DIR%\node_modules" (
    echo [INFO] 依赖已就绪，跳过安装
) else (
    echo [INFO] 正在安装依赖，请稍候（首次较慢）...
    pushd "%~dp0%SRC_DIR%"
    "%BUN_EXE%" install --frozen-lockfile --linker hoisted
    if errorlevel 1 (
        echo [WARN] frozen lockfile 安装失败，尝试普通安装...
        "%BUN_EXE%" install --linker hoisted
    )
    set "INSTALL_ERR=%errorlevel%"
    popd
    if not "%INSTALL_ERR%"=="0" (
        echo [ERROR] 依赖安装失败，请检查网络后重试
        pause
        exit /b 1
    )
)

rem env vars
set MITM_PROXY_ENABLED=false
set PORT=8191
rem browser pool default 2 (stability/memory tradeoff; override via BROWSER_POOL_SIZE in .env)
set BROWSER_POOL_SIZE=2

rem bundled Redis: auto-start for TRAWL session cache (Tier 2 fast-path)
rem locate redis-server.exe: support both redis\redis-server.exe and redis\Redis-*\redis-server.exe layouts
set "REDIS_EXE="
set REDIS_URL=
if exist "redis\redis-server.exe" (
    set "REDIS_EXE=redis\redis-server.exe"
) else (
    for /d %%D in ("redis\Redis-*") do (
        if exist "%%D\redis-server.exe" set "REDIS_EXE=%%D\redis-server.exe"
    )
)
if defined REDIS_EXE (
    echo [INFO] 检测到内置 Redis: %REDIS_EXE%，正在启动...
    if exist "%SystemRoot%\System32\cscript.exe" (
        rem 通过 VBS 以隐藏窗口方式启动 Redis，不显示 CMD 窗口
        > "%TEMP%\trawl-redis-hidden.vbs" echo Set sh = CreateObject^("WScript.Shell"^)
        >> "%TEMP%\trawl-redis-hidden.vbs" echo sh.Run """%~dp0%REDIS_EXE%"" --port 6380 --save """" --appendonly no", 0, False
        cscript //nologo "%TEMP%\trawl-redis-hidden.vbs"
    ) else (
        rem 系统缺少 Windows Script Host 时回退为最小化窗口启动
        start "TRAWL-Redis" /min "%~dp0%REDIS_EXE%" --port 6380 --save "" --appendonly no
    )
    del "%TEMP%\trawl-redis-hidden.vbs" >nul 2>&1
    set "REDIS_LAUNCHED=1"
) else (
    echo [INFO] 未发现内置 Redis，TRAWL 将以无缓存模式运行
)
rem cscript/start 本身成功不等于 redis-server 真起来了（端口被残留实例占用、exe 损坏时
rem 它会静默退出），旧的「看 cscript 退出码」判断会造成假成功。改为以端口 6380 实际进入
rem LISTENING 为准，最多等约 20 秒，超时则明确降级为无缓存模式。
if not "%REDIS_LAUNCHED%"=="1" goto :RedisDone
set /a REDIS_WAIT=0
:WaitRedis
netstat -ano | findstr /R /C:":6380 .*LISTENING" >nul 2>&1 && goto :RedisReady
set /a REDIS_WAIT+=1
if %REDIS_WAIT% lss 20 (
    rem 用 ping 做延时：timeout 在输入重定向/非交互场景下会直接报错
    ping -n 2 127.0.0.1 >nul
    goto :WaitRedis
)
echo [WARN] Redis 启动后未就绪（端口 6380 未监听，可能被残留实例占用），TRAWL 将以无缓存模式运行
goto :RedisDone
:RedisReady
set REDIS_URL=redis://127.0.0.1:6380
echo [INFO] Redis 已就绪（端口 6380），TRAWL 会话缓存已启用
:RedisDone

echo.
echo [INFO] 服务启动中...
echo [INFO] API 地址: http://localhost:%PORT%
echo [INFO] 健康检查: http://localhost:%PORT%/health
echo.
echo [提示] 按 Ctrl+C 停止服务
echo.

rem start service (cwd stays at package root so bun reads root .env)
"%BUN_EXE%" run "%SRC_DIR%\apps\api\src\index.ts"

if errorlevel 1 (
    echo.
    echo [ERROR] 服务启动失败
    pause
)
exit /b %errorlevel%

rem ---------- 未安装 git 且本地无源码时的明确报错 ----------
:NoGit
echo [ERROR] 本机未安装 git，且便携包内没有自带源码，无法在线获取 TRAWL 源码。
echo [ERROR] 请先安装 git（https://git-scm.com）后重试，或重新完整解压自带源码的便携包。
pause
exit /b 1
