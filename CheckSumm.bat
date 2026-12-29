@echo off
chcp 65001 >nul
set "PS_EXE=C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"
set "SCRIPT_PATH=%~dp0CheckSumm.ps1"

if not exist "%PS_EXE%" (
    echo [ERROR] PowerShell 5.1 not found at: %PS_EXE%
    pause
    exit /b 1
)

if not exist "%SCRIPT_PATH%" (
    echo [ERROR] Script file not found: %SCRIPT_PATH%
    pause
    exit /b 1
)

start "CheckSumm - Проверка SHA-256" "%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_PATH%" %*
exit /b 0
