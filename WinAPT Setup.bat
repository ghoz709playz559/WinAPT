@echo off
setlocal EnableExtensions EnableDelayedExpansion
title WinAPT Setup
for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"

>nul 2>&1 "%SYSTEMROOT%\system32\cacls.exe" "%SYSTEMROOT%\system32\config\system"

REM --> If error flag set, we do not have admin.
if '%errorlevel%' NEQ '0' (
    echo Requesting administrative privileges...
    goto UACPrompt
) else ( goto gotAdmin )

:UACPrompt
    echo Set UAC = CreateObject^("Shell.Application"^) > "%temp%\getadmin.vbs"
    set params = %*:"="
    echo UAC.ShellExecute "cmd.exe", "/c %~s0 %params%", "", "runas", 1 >> "%temp%\getadmin.vbs"

    "%temp%\getadmin.vbs"
    del "%temp%\getadmin.vbs"
    exit /B

:gotAdmin
    pushd "%CD%"
    CD /D "%~dp0"

cls
echo ::::::::::::::::::::::::::::::::::
echo :: WinAPT Package Manager Setup ::
echo ::::::::::::::::::::::::::::::::::
echo.
echo Welcome to WinAPT package manager setup!
echo This script will install WinAPT package manager on your system.
echo.
set /p "confirm=Do you want to continue? [Y/n] "
if /i "!confirm!"=="N" goto end
if /i "!confirm!"=="Y" goto install
exit /b 0

:install
cls
echo ::::::::::::::::::::::::::::::::::
echo :: WinAPT Package Manager Setup ::
echo ::::::::::::::::::::::::::::::::::
echo.
echo !ESC![0;32mInstalling dependencies...!ESC![0m
echo.
echo !ESC![90mInstalling Chocolatey...!ESC![0m
powershell -c "irm https://community.chocolatey.org/install.ps1|iex"
echo.
echo !ESC![90mInstalling WinGet...!ESC![0m
powershell -c "Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe"
echo.
echo !ESC![90mInstalling Git...!ESC![0m
winget install --id Git.Git -e
pause