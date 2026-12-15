@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"
set "WINAPT_DIR=C:\Program Files\WinAPT"
if not exist "C:\Program Files\Git\cmd\git.exe" (
    echo Installing Git for Windows...
    winget install --id Git.Git -e --source winget
    if errorlevel 1 (
        echo !ESC![0;31mE:!ESC![0m Failed to install Git.
        goto fail
    )
)

if not exist "packages" mkdir packages
if not exist "%WINAPT_DIR%\cache" mkdir "%WINAPT_DIR%\cache" >nul

if "%~1"=="" goto info
if /i "%~1"=="--help" goto help
if /i "%~1"=="--configure" goto configureapt
if /i "%~1"=="--version" goto version
if /i "%~1"=="--info" goto infor
if /i "%~1"=="-?" goto help
if /i "%~1"=="--debug-help" goto debughelp
if /i "%~1"=="-Dh" goto debughelp

goto info

:info
echo !ESC![1;97mdpkg:!ESC![0m !ESC![0;91merror:!ESC![0m need an action option
if not exist "%WINAPT_DIR%\resources\libs\dpkg\screens\info" goto componentmissing
type "%WINAPT_DIR%\resources\libs\dpkg\screens\info"
goto end

:help
if not exist "%WINAPT_DIR%\resources\libs\dpkg\screens\info" goto componentmissing
type "%WINAPT_DIR%\resources\libs\dpkg\screens\help"
goto end

:fail
endlocal
exit /b 1

:end
endlocal
exit /b 0

:configureapt
if "%~2"=="-a" (
    timeout 0 >nul
    echo Reading package lists... Done
    timeout 0 >nul
    echo Building dependency tree... Done
    timeout 0 >nul
    echo Reading state information... Done
    timeout 0 >nul
    echo Initializing setup...
    timeout 3 >nul
    echo Configuring apt...
    timeout 4 >nul
    move "%WINAPT_DIR%\storage\framework\lock" "%WINAPT_DIR%\resources\libs\apt\lists\" >nul
    move "%WINAPT_DIR%\storage\framework\lock-frontend" "%WINAPT_DIR%\resources\libs\dpkg\" >nul
    echo Configured Successfully
)
goto end

:version
echo Windows 'dpkg' package management program version 1.23.7 [windows-amd64]
echo This is free software; see the GNU General Public License version 2 or
echo later for copying conditions. There is NO warranty.
echo.
echo This program is running WinAPT, A port of APT on windows. Terms may apply
goto end

:infor
if "%~2"=="" (
    echo !ESC![1;97mdpkg-debx:!ESC![0m !ESC![0;91merror:!ESC![0m --info needs a .debx filename argument

    echo.
    echo Type dpkg --help for help about installing and deinstalling packages.
    echo echo This program is running WinAPT, A port of APT on windows. Terms may apply
)
goto end

:debughelp
if not exist "%WINAPT_DIR%\resources\libs\dpkg\screens\debughelp" goto componentmissing
type "%WINAPT_DIR%\resources\libs\dpkg\screens\debughelp"
echo.
echo [Please note some of this options are still not available on WinAPT]