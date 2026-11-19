@echo off
setlocal EnableDelayedExpansion
title Universal XMRig & Wsvcz Trojan Eradicator v2.0

:: Elevate to Administrator if not already running as Admin
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo ========================================================
    echo  Requesting Administrator Privileges...
    echo ========================================================
    echo.
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process cmd -ArgumentList '/c \"\"%~dpnx0\"\" %*' -Verb RunAs"
    exit /b
)

:: Change to current directory
cd /d "%~dp0"

:: Pass command-line arguments to PowerShell
if "%1"=="/clean" goto clean
if "%1"=="-clean" goto clean
if "%1"=="/audit" goto audit
if "%1"=="-audit" goto audit
if "%1"=="/immunize" goto immunize
if "%1"=="-immunize" goto immunize
if "%1"=="/clearlogs" goto clearlogs
if "%1"=="-clearlogs" goto clearlogs

:: Default: Open interactive menu
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Universal-Miner-Remover.ps1" -Mode Menu
exit /b

:clean
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Universal-Miner-Remover.ps1" -Mode Clean
exit /b

:audit
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Universal-Miner-Remover.ps1" -Mode Audit
exit /b

:immunize
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Universal-Miner-Remover.ps1" -Mode Immunize
exit /b

:clearlogs
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Universal-Miner-Remover.ps1" -Mode ClearLogs
exit /b
