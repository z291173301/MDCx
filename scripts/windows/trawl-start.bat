@echo off
rem This file re-launches itself in a fresh cmd process AFTER switching the console
rem to the code page it is encoded in (65001 for this UTF-8 source, 936 for the GBK
rem copy the packaging workflow ships), so the CJK body below is always decoded
rem with the right code page: a batch file is decoded with the console code page
rem captured when its cmd process starts, and a host whose start code page differs
rem (CI runners, non-Chinese Windows) would decode the body wrongly.
rem
rem The stub and the self-test section below are pure ASCII on purpose: a non-ASCII
rem byte inside them would be decoded with the host's wrong code page and would
rem shift cmd's read offset for every line after it. Keeping them ASCII makes the
rem packaged self-test gate independent of the host code page.
rem
rem Line endings matter too: cmd.exe mis-parses a batch file whose lines end with a
rem bare LF, so the packaging workflow writes CRLF into the package.
if /i "%~1"=="gbk" goto :gbkready
rem ASCII-ONLY REGION - no non-ASCII byte may appear below this line.
rem A batch file is decoded with the console code page captured when its cmd
rem process starts, so on a host whose start code page differs (CI runners,
rem non-Chinese Windows) the CJK body below would be decoded with the wrong
rem code page and cmd's read offset would drift from the first CJK byte on.
rem This stub therefore re-launches the file in a fresh cmd AFTER switching
rem the console to the code page this file is encoded in. Any non-ASCII byte
rem inside the stub would be decoded with the host's wrong code page and would
rem break exactly the guarantee the stub exists to provide.
for /f "tokens=2 delims=:" %%C in ('chcp') do set "ORIG_CP=%%C"
rem strip the leading blank chcp prints ("Active code page: 437" -> " 437")
set "ORIG_CP=%ORIG_CP: =%"
chcp 65001 >nul
cmd /d /c "%~f0" gbk %*
exit /b %errorlevel%
:gbkready
shift /1
setlocal enabledelayedexpansion
chcp 65001 >nul
title TRAWL - Cloudflare Bypass

echo ========================================
echo   TRAWL - Cloudflare Bypass Service
echo   Windows Portable Edition
echo ========================================
echo.

cd /d "%~dp0"

rem ===== ASCII-ONLY SECTION (no non-ASCII byte may appear in this block) =====
rem The packaging workflow runs this file with --check-cache as an end-to-end
rem gate, and that gate must stay reliable on any host: this block is pure ASCII
rem and sits before the first CJK byte of the file, so cmd parses it identically
rem whatever code page the console starts with. Keep it that way - a CJK byte
rem above the checks would shift cmd's read offset for every line after it.
rem
rem Mode switch: --check-cache only verifies that the bundled Camoufox offline
rem cache resolves to a usable browser build and then exits. It starts no
rem service, so the packaging workflow can run it against the finished
rem package as an end-to-end gate (exit code 0 = pass).
set "SELF_TEST=0"
if /i "%~1"=="--check-cache" set "SELF_TEST=1"

rem ------------------------------------------------------------------
rem Bundled Camoufox browser (camoufox 0.5+ multi-version layout), shipped
rem at the package ROOT under camoufox\ (NOT .cache\camoufox):
rem   camoufox\browsers\<repo>\<version>\camoufox.exe
rem   camoufox\config.json  {"active_version":"browsers/<repo>/<version>"}
rem   camoufox\geoip\mmdb\*.mmdb  GeoIP database
rem   camoufox\fpgen\              fingerprint model
rem   camoufox\browsers\<repo>\<version>\addons\  bundled plugins (UBO etc.)
rem
rem IMPORTANT: in cmd, a * inside if exist / for /d matches within one path
rem component and never crosses a separator, so "browsers\*\*\camoufox.exe"
rem can never match ( ** is just * ). Enumerate the two directory levels
rem explicitly instead.
rem ------------------------------------------------------------------
set "CAMOUFOX_CACHE_ROOT=%~dp0camoufox"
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

rem Self-test mode: the bundled cache must be complete and usable.
rem cmd quirk worth knowing: an "exit /b N" that is not the last statement of
rem its enclosing block loses its exit code - cmd defers the exit until that
rem block ends and resets the errorlevel on the way. Every failure path below
rem therefore keeps "exit /b" as the final statement of its own block.
rem Report every missing item (not just the last one) and print the probed
rem root, so a stale package layout is told apart from a really broken one.
set "SELF_TEST_ERR="
if "%SELF_TEST%"=="1" (
    if not defined CAMOUFOX_BROWSER_EXE (
        echo [CHECK] FAIL: no browser build under browsers
        set "SELF_TEST_ERR=1"
    )
    if not exist "%CAMOUFOX_CACHE_ROOT%\geoip\mmdb\*.mmdb" (
        echo [CHECK] FAIL: missing GeoIP database geoip\mmdb\*.mmdb
        set "SELF_TEST_ERR=1"
    )
    if not exist "%CAMOUFOX_CACHE_ROOT%\fpgen\values.dat" (
        echo [CHECK] FAIL: missing fingerprint model fpgen\values.dat
        set "SELF_TEST_ERR=1"
    )
)
if "%SELF_TEST%"=="1" if defined SELF_TEST_ERR (
    echo [CHECK] PROBED ROOT: %CAMOUFOX_CACHE_ROOT%
    exit /b 1
)
if "%SELF_TEST%"=="1" (
    echo [CHECK] PASS: %CAMOUFOX_BROWSER_EXE%
    exit /b 0
)
rem ===== end of ASCII-only section - CJK content may appear from here on =====

rem 直接使用包内 Camoufox：绝不设置 TRAWL_CAMOUFOX_CACHE_SEED_DIR —— trawl 的
rem prepareBundledCache 拿到它会执行 cp(seed, INSTALL_DIR)，而 INSTALL_DIR 即将
rem 成为指向包内 camoufox 目录的 junction，对自身复制会失控。显式清空，防御 .env 等途径。
set "TRAWL_CAMOUFOX_CACHE_SEED_DIR="
if exist "%CAMOUFOX_CACHE_ROOT%" (
    echo [INFO] 检测到内置 Camoufox 浏览器（包根 camoufox 目录），将以目录联接（junction）直接使用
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
rem The bundled browser is consumed via the junction below; nothing hands it over.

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

rem ------------------------------------------------------------------
rem 直接使用包内 Camoufox：把 camoufox 库自行解析的 INSTALL_DIR
rem （%LOCALAPPDATA%\camoufox\camoufox\Cache）变成指向包根 camoufox 目录
rem 的目录联接（junction）：
rem   - 启动的浏览器就是包内本体：不复制 2.8GB、秒级就绪、全程离线，
rem     开箱即用，无需任何下载或安装步骤；
rem   - 不设置任何 CAMOUFOX_* 路径变量，trawl 指纹池保持全 OS（fingerprint.ts
rem     按 fonts\windows 子目录判断 Windows 字体，包内平铺布局没有该子目录，
rem     直接指路会让指纹池退化成只剩 Linux）；
rem   - 用户删除 LOCALAPPDATA 下的缓存后，下次启动自动重建联接（自愈），
rem     不存在"缺构建即报错"的死路 —— 报错仅在包内与用户缓存都没有浏览器时。
rem 既有真目录的处理（先原子改名再换联接，失败可回退，避免半删除状态）：
rem   - active_version 与包内一致 → 是此前播种/复制的副本，换成联接并清理；
rem   - 不一致 → 视为用户自装的浏览器，保留不动并提示。
rem ------------------------------------------------------------------
if not defined CAMOUFOX_CACHE_TARGET set "CAMOUFOX_CACHE_TARGET=%LOCALAPPDATA%\camoufox\camoufox\Cache"
if not defined CAMOUFOX_CACHE_PARENT set "CAMOUFOX_CACHE_PARENT=%LOCALAPPDATA%\camoufox\camoufox"
if not defined CAMOUFOX_BROWSER_EXE (
    if exist "%CAMOUFOX_CACHE_TARGET%\config.json" (
        echo [WARN] 包内 Camoufox 缓存不完整，将使用用户缓存目录已有的浏览器
        goto :CamoufoxCacheReady
    )
    echo [ERROR] 包内 Camoufox 缓存不完整（缺 browsers\^<repo^>\^<version^>\camoufox.exe），
    echo [ERROR] 且用户缓存目录没有任何浏览器，无法离线启动。
    echo [ERROR] 请重新完整解压便携包；或联网执行 bun x camoufox fetch 后重试。
    pause
    exit /b 1
)
rem 目标已是联接：有效则直接用；悬空（包被移动/删除）则拆掉重建
dir /AL /B "%CAMOUFOX_CACHE_PARENT%" 2>nul | findstr /X /C:"Cache" >nul 2>&1
if not errorlevel 1 (
    if exist "%CAMOUFOX_CACHE_TARGET%\config.json" (
        echo [INFO] Camoufox 用户缓存目录已联接到包内浏览器，直接使用
        goto :CamoufoxCacheReady
    )
    rmdir "%CAMOUFOX_CACHE_TARGET%" >nul 2>&1
)
rem 目标是真目录：与包内同版本（此前播种/复制的副本）则换成联接；不同版本保留用户自装
set "REPLACE_CACHE=1"
if exist "%CAMOUFOX_CACHE_TARGET%\config.json" (
    if exist "%CAMOUFOX_CACHE_ROOT%\config.json" (
        call :ReadActiveVersion "%CAMOUFOX_CACHE_TARGET%\config.json" TARGET_ACTIVE
        call :ReadActiveVersion "%CAMOUFOX_CACHE_ROOT%\config.json" PKG_ACTIVE
        if /i "!TARGET_ACTIVE!"=="!PKG_ACTIVE!" (set "REPLACE_CACHE=1") else set "REPLACE_CACHE=0"
    ) else (
        set "REPLACE_CACHE=0"
    )
)
if exist "%CAMOUFOX_CACHE_TARGET%" if "%REPLACE_CACHE%"=="0" (
    echo [WARN] 用户缓存目录的浏览器版本与包内不同，保留使用: %CAMOUFOX_CACHE_TARGET%
    goto :CamoufoxCacheReady
)
if exist "%CAMOUFOX_CACHE_TARGET%" (
    echo [INFO] 检测到此前的 Camoufox 缓存副本（与包内同版本），改为直接使用包内本体...
    if exist "%CAMOUFOX_CACHE_PARENT%\Cache.old-seeded" rmdir /s /q "%CAMOUFOX_CACHE_PARENT%\Cache.old-seeded" >nul 2>&1
    ren "%CAMOUFOX_CACHE_TARGET%" "Cache.old-seeded" >nul 2>&1
    if exist "%CAMOUFOX_CACHE_TARGET%" (
        echo [WARN] 旧缓存目录改名失败（可能服务正在运行占用文件），本次继续使用现有目录
        goto :CamoufoxCacheReady
    )
)
if not exist "%CAMOUFOX_CACHE_PARENT%" mkdir "%CAMOUFOX_CACHE_PARENT%" >nul 2>&1
mklink /J "%CAMOUFOX_CACHE_TARGET%" "%CAMOUFOX_CACHE_ROOT%" >nul 2>&1
if errorlevel 1 (
    echo [WARN] 目录联接创建失败，尝试回退为使用旧副本
    if exist "%CAMOUFOX_CACHE_PARENT%\Cache.old-seeded" ren "%CAMOUFOX_CACHE_PARENT%\Cache.old-seeded" "Cache" >nul 2>&1
    goto :CamoufoxCacheReady
)
echo [INFO] Camoufox 用户缓存目录已联接到包内浏览器（不再复制浏览器本体）
if exist "%CAMOUFOX_CACHE_PARENT%\Cache.old-seeded" (
    echo [INFO] 正在清理旧缓存副本 Cache.old-seeded（约 2.8GB，请稍候）...
    rmdir /s /q "%CAMOUFOX_CACHE_PARENT%\Cache.old-seeded" >nul 2>&1
)

:CamoufoxCacheReady
if not exist "%CAMOUFOX_CACHE_TARGET%\config.json" (
    echo [ERROR] Camoufox 缓存目录不可用: %CAMOUFOX_CACHE_TARGET%
    echo [ERROR] 联接未建立且无本地副本，无法离线启动。请检查包内 camoufox 目录完整性。
    pause
    exit /b 1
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

rem 先留住服务退出码：后面的 echo/pause/chcp 都会改写 errorlevel
set "TRAWL_RC=%errorlevel%"
if errorlevel 1 (
    echo.
    echo [ERROR] 服务启动失败
    pause
)
rem 恢复进入前的控制台代码页（由顶部 ASCII 引导块记录）
if defined ORIG_CP chcp %ORIG_CP% >nul
exit /b %TRAWL_RC%

rem ---------- 未安装 git 且本地无源码时的明确报错 ----------
:NoGit
echo [ERROR] 本机未安装 git，且便携包内没有自带源码，无法在线获取 TRAWL 源码。
echo [ERROR] 请先安装 git（https://git-scm.com）后重试，或重新完整解压自带源码的便携包。
pause
if defined ORIG_CP chcp %ORIG_CP% >nul
exit /b 1

rem ---------- 辅助：读 config.json 的 active_version 到指定变量 ----------
:ReadActiveVersion
set "%~2="
for /f "usebackq delims=" %%A in (`powershell -NoProfile -Command "(Get-Content -Raw -LiteralPath '%~1' | ConvertFrom-Json).active_version" 2^>nul`) do set "%~2=%%A"
exit /b 0
