@echo off
rem This file re-launches itself in a fresh cmd process AFTER switching the console
rem to UTF-8, so the CJK body below is always decoded with the right code page: a
rem batch file is decoded with the console code page captured when its cmd
rem process starts, and parsing UTF-8 bytes as GBK (936) corrupts CJK lines into
rem bogus commands.
rem
rem The stub below is pure ASCII on purpose: a non-ASCII byte inside it would be
rem decoded with the host's wrong code page and would shift cmd's read offset for
rem every line after it.
rem
if /i "%~1"=="u8" goto :u8ready
rem ASCII-ONLY REGION - no non-ASCII byte may appear below this line.
rem The original code page is recorded here so that it can be restored at the
rem end of the script (see the chcp lines near the exit); the recorded value
rem is kept in ORIG_CP and stripped of the blank chcp prints in front of it.
for /f "tokens=2 delims=:" %%C in ('chcp') do set "ORIG_CP=%%C"
set "ORIG_CP=%ORIG_CP: =%"
chcp 65001 >nul
cmd /d /c "%~f0" u8 %*
exit /b %errorlevel%
:u8ready
shift /1
setlocal enabledelayedexpansion
chcp 65001 >nul
title TRAWL - Close

rem ============================================================
rem  trawl-close.bat
rem  一键关闭 trawl-start.bat 启动的全部进程：
rem    1) TRAWL API      - bun.exe 运行 apps\api\src\index.ts (端口 8191，MITM 8192)
rem    2) Camoufox 浏览器 - 包根 camoufox\ 里的 camoufox.exe 及其子进程
rem                        (plugin-container.exe / private_browsing.exe / nmhproxy.exe)
rem    3) 内置 Redis      - redis\redis-server.exe (端口 6380)
rem  不需要管理员权限：自己的进程自己就能结束。只有端口确实没清掉、
rem  且当前不是管理员时，才在最后请求提权再跑一次。
rem  由 trawl-close.vbs 以隐藏窗口 + 提权方式调用时，请带 hidden 参数
rem  （跳过末尾 pause，避免隐藏窗口卡住不退出）。
rem ============================================================

cd /d "%~dp0"

echo ========================================
echo   TRAWL - 一键关闭
echo ========================================
echo.

rem ---------- 1/5 关闭 TRAWL API (bun，只杀命令行含 trawl/index.ts 的进程，避免误杀) ----------
echo [1/5] 正在关闭 TRAWL API (bun, 端口 8191/8192)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-CimInstance Win32_Process -Filter 'Name = ''bun.exe''' | Where-Object { $_.CommandLine -like '*index.ts*' -or $_.CommandLine -like '*trawl*' -or $_.CommandLine -like '*apps\api*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }"
echo        完成。

rem ---------- 2/5 关闭 Camoufox 浏览器进程族 (命令行含 camoufox 才杀，避免误杀用户自己的 Firefox) ----------
echo [2/5] 正在关闭 Camoufox 浏览器进程...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$names = @('camoufox.exe','plugin-container.exe','private_browsing.exe','nmhproxy.exe','firefox.exe'); Get-CimInstance Win32_Process | Where-Object { $names -contains $_.Name -and $_.CommandLine -like '*camoufox*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }"
rem 兜底：按镜像名直接结束 camoufox 主进程（该名字只属于 Camoufox，不会误伤 Firefox）
taskkill /F /IM camoufox.exe >nul 2>&1
echo        完成。

rem ---------- 3/5 关闭内置 Redis（只认 --port 6380，避免误杀用户自建的 Redis） ----------
echo [3/5] 正在关闭 Redis (端口 6380)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-CimInstance Win32_Process -Filter 'Name = ''redis-server.exe''' | Where-Object { $_.CommandLine -like '*6380*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }"
rem 故意不用 taskkill /IM blanket 结束：用户自建的 Redis（如默认 6379）不应被波及。
rem 若 PowerShell 不可用，后续步骤 4 会按端口 6380 兜底（带进程名白名单）。
echo        完成。

rem ---------- 4/5 按端口兜底：占用 8191 / 8192 / 6380 的残留进程（仅白名单内进程名才结束） ----------
echo [4/5] 正在清理残留端口占用 (8191 / 8192 / 6380)...
call :KillPort 8191
call :KillPort 8192
call :KillPort 6380
echo        完成。

rem ---------- 5/5 按窗口标题兜底（可见窗口启动的 TRAWL-Redis / TRAWL 控制台） ----------
echo [5/5] 正在关闭残留控制台窗口...
rem 必须精确匹配：TRAWL* 通配会误杀本脚本自己的窗口（标题为 TRAWL - Close）
taskkill /F /FI "WINDOWTITLE eq TRAWL-Redis" >nul 2>&1
taskkill /F /FI "WINDOWTITLE eq TRAWL - Cloudflare Bypass" >nul 2>&1
echo        完成。

echo.
echo ---------- 检查结果 ----------
call :CheckPort 8191 "API"
call :CheckPort 8192 "MITM"
call :CheckPort 6380 "Redis"
echo.
rem ---------- 按需提权：平时自己的进程自己就能关，不弹 UAC；只有端口确实没清掉、
rem ---------- 且当前不是管理员时，才请求提权再跑一次（跨用户/系统级残留才需要）。
set "STILL_BLOCKED=0"
netstat -ano | findstr /R /C:":8191 .*LISTENING" >nul 2>&1 && set "STILL_BLOCKED=1"
netstat -ano | findstr /R /C:":8192 .*LISTENING" >nul 2>&1 && set "STILL_BLOCKED=1"
netstat -ano | findstr /R /C:":6380 .*LISTENING" >nul 2>&1 && set "STILL_BLOCKED=1"
if "%STILL_BLOCKED%"=="0" goto :FinishClose
net session >nul 2>&1
if %errorlevel%==0 goto :FinishClose
echo [INFO] 部分端口仍被占用，正在请求管理员权限后重试...
rem 组装提权重启命令：带参时透传参数（u8 hidden 会走快速通道）；hidden（vbs 隐藏调用）
rem 时提权重启的窗口同样保持隐藏，避免关闭流程中途弹出黑色控制台。
set "RELAUNCH_PS=Start-Process -FilePath '%~f0'"
if not "%~1"=="" set "RELAUNCH_PS=%RELAUNCH_PS% -ArgumentList '%*'"
if /i "%~1"=="hidden" set "RELAUNCH_PS=%RELAUNCH_PS% -WindowStyle Hidden"
rem try/catch 把 UAC 取消/提权失败转成非零退出码；2>nul 吞掉可能漏出的错误流
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { %RELAUNCH_PS% -Verb RunAs } catch { exit 1 }" 2>nul
if errorlevel 1 (
    if /i "%~1"=="hidden" (
        rem 隐藏模式下用户看不到任何输出：UAC 取消/提权失败时弹窗告知，避免「以为关了其实没关」
        powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; [void][System.Windows.Forms.MessageBox]::Show('部分 TRAWL 端口（8191/8192/6380）未被释放，且管理员授权（UAC）被取消或提权失败。请右键 trawl-close.bat 选择「以管理员身份运行」后重试。', 'TRAWL 关闭未完成', 0, 48)" >nul 2>&1
    ) else (
        echo [WARN] 提权失败或 UAC 已取消。请右键本脚本选择“以管理员身份运行”。
        pause
    )
)
if defined ORIG_CP chcp %ORIG_CP% >nul
endlocal
exit /b 0
:FinishClose
echo [DONE] 关闭流程执行完毕。如端口仍被占用，请用 netstat -ano ^| findstr :端口 查看 PID 后手动处理。
if /i "%~1"=="hidden" (
    endlocal
    exit /b 0
)
if defined ORIG_CP chcp %ORIG_CP% >nul
pause
endlocal
exit /b 0

rem ---------- 子程序：结束监听指定端口的进程 ----------
:KillPort
set "KPORT=%~1"
for /f "tokens=5" %%P in ('netstat -ano ^| findstr /R /C:":%KPORT% .*LISTENING"') do (
    if not "%%P"=="0" (
        if not "%%P"=="4" (
            call :KillPid %%P
        )
    )
)
exit /b 0

rem ---------- 子程序：按 PID 结束进程（带进程名白名单，防止误杀占用同端口的其它软件） ----------
:KillPid
set "KPid=%~1"
set "KName=?"
for /f "tokens=1 delims=," %%N in ('tasklist /FI "PID eq %KPid%" /NH /FO CSV 2^>nul') do set "KName=%%~N"
if /i "%KName%"=="bun.exe" goto :DoKillPid
if /i "%KName%"=="node.exe" goto :DoKillPid
if /i "%KName%"=="python.exe" goto :DoKillPid
if /i "%KName%"=="pythonw.exe" goto :DoKillPid
if /i "%KName%"=="redis-server.exe" goto :DoKillPid
if /i "%KName%"=="camoufox.exe" goto :DoKillPid
if /i "%KName%"=="firefox.exe" goto :DoKillPid
if /i "%KName%"=="plugin-container.exe" goto :DoKillPid
if /i "%KName%"=="private_browsing.exe" goto :DoKillPid
if /i "%KName%"=="nmhproxy.exe" goto :DoKillPid
echo [INFO] 跳过非 TRAWL 进程：[%KName%] PID %KPid%
exit /b 0
:DoKillPid
taskkill /F /PID %KPid% >nul 2>&1
exit /b 0

rem ---------- 子程序：检查端口是否已释放 ----------
:CheckPort
set "CPORT=%~1"
set "CNAME=%~2"
netstat -ano | findstr /R /C:":%CPORT% .*LISTENING" >nul 2>&1
if %errorlevel%==0 (
    echo [WARN] 端口 %CPORT% / %CNAME% 仍被占用。
) else (
    echo [OK]   端口 %CPORT% / %CNAME% 已释放。
)
exit /b 0
