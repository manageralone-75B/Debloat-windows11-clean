@echo off
chcp 65001 >nul
title Windows 11 Clean Debloat

:: Check for Administrator privileges, auto-prompt UAC if not elevated
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting Administrator privileges...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

if not exist "%~dp0debloat-win11.ps1" (
    echo [ERROR] File not found: debloat-win11.ps1
    echo Please keep Run-Debloat.bat and debloat-win11.ps1 in the same folder.
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0debloat-win11.ps1"
echo.
pause
