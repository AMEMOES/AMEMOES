@echo off
setlocal
chcp 65001 >nul

where pwsh >nul 2>nul
if not errorlevel 1 (
    pwsh -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\sync-to-github.ps1" %*
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\sync-to-github.ps1" %*
)
set "SYNC_EXIT=%ERRORLEVEL%"

rem 双击运行时保留窗口，方便查看成功或失败信息；带参数调用时不暂停。
if "%~1"=="" pause
exit /b %SYNC_EXIT%
