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
if not exist "%WINAPT_DIR%\cache" mkdir "%WINAPT_DIR\cache"

if "%~1"=="" goto help
if /i "%~1"=="update" goto update
if /i "%~1"=="install" goto install
if /i "%~1"=="remove" goto remove
if /i "%~1"=="help" goto help
if /i "%~1"=="shell" goto shell
if /i "%~1"=="exec" goto exec
if /i "%~1"=="autoremove" goto autoremove

echo !ESC![0;31mE:!ESC![0m Invalid operation: %~1
goto fail

:shell
if exist "%WINAPT_DIR%\config\packages\shell.bat" (
    call "%WINAPT_DIR%\config\packages\shell.bat"
    echo Bye.
    goto end
) else (
    echo !ESC![0;31mE:!ESC![0m Invalid operation: %~1
    goto end
)

:update
if not exist "C:\Program Files\WinAPT\resources\libs\updatehandler.dll" goto updatehdhfailed
fltmc >nul 2>&1
if errorlevel 1 (
    echo !ESC![0;31mE:!ESC![0m This operation requires administrative privileges.
    goto fail
)
echo Updating package lists...
if exist "%WINAPT_DIR%\config\packages" rmdir /s /q "%WINAPT_DIR%\config\packages"
git clone https://github.com/ghoz709playz559/packages.git "%WINAPT_DIR%\config\packages" 2>nul
if errorlevel 1 (
    echo !ESC![0;31mE:!ESC![0m Failed to download package lists.
    goto fail
)
if not exist "config\packages\InstallFinish" type nul > "%WINAPT_DIR%\config\packages\InstallFinish"
echo Reading package lists... Done
echo Building dependency tree... Done
echo Reading state information... Done
echo Update complete!
mkdir "%WINAPT_DIR%\storage\framework"
echo Update Complete at %DATE% %TIME% > "%WINAPT_DIR%\storage\framework\UpdateFinish"
goto end

:install
if "%~2"=="" (
    echo Reading package lists... Done
    timeout 0 >nul
    echo Building dependency tree... Done
    timeout 0 >nul
    echo Reading state information... Done
    for /f %%A in ('dir "packages\" /ad /b 2^>nul ^| find /c /v ""') do set "COUNT=%%A"
    timeout 1 >nul
    echo !COUNT! installed, 0 to remove, 0 autoremoved.
    goto end
)

if not exist "%WINAPT_DIR%\config\packages\InstallFinish" (
    echo !ESC![0;31mE:!ESC![0m No packages initialize. Please run 'apt update' first.
    goto fail
)

if exist "%WINAPT_DIR%\config\packages\%~2.bat" goto pkgconfirm

echo Reading package lists... Done
timeout 0 >nul
echo Building dependency tree... Done
timeout 0 >nul
echo Reading state information... Done
timeout 1 >nul
echo The following packages will be installed:
echo    %~2
set "input="
set /p "input=Do you want to continue? [Y/n] "
if /i "!input!"=="N" goto end
if not "!input!"=="" if /i not "!input!"=="Y" (
    echo Aborted.
    goto end
)
goto packagewininstall

:pkgwininstall
set "WINGET_LOG=%TEMP%\winapt-winget-output.txt"
winget install --id "%~2" -e --location "%WINAPT_DIR%\%~2" >"!WINGET_LOG!" 2>&1
set "WINGET_EXIT=!errorlevel!"

findstr /c:"No package found matching input criteria." "!WINGET_LOG!" >nul
if not errorlevel 1 (
    echo !ESC![0;31mE:!ESC![0m Unable to locate package %~2
    del "!WINGET_LOG!" >nul 2>&1
    goto fail
)

type "!WINGET_LOG!"
del "!WINGET_LOG!" >nul 2>&1

if not "!WINGET_EXIT!"=="0" (
    echo !ESC![0;31mE:!ESC![0m Failed to install package %~2. Package may be already present or You don't have a internet connection
    goto fail
)
goto end

:pkgconfirm
echo Reading package lists... Done
timeout 0 >nul
echo Building dependency tree... Done
timeout 0 >nul
echo Reading state information... Done
timeout 1 >nul
echo The following packages will be installed:
echo    %~2
set "input="
set /p "input=Do you want to continue? [Y/n] "
if /i "!input!"=="N" goto end
if not "!input!"=="" if /i not "!input!"=="Y" (
    echo Aborted.
    goto end
)
goto pkginstall

:pkginstall
fltmc >nul 2>&1
if errorlevel 1 (
    echo !ESC![0;31mE:!ESC![0m This operation requires administrative privileges.
    goto fail
)

call "%WINAPT_DIR%\config\packages\%~2.bat"
if errorlevel 1 (
    echo !ESC![0;31mE:!ESC![0m Package preparation failed: %~2
    goto fail
)

if not exist "%WINAPT_DIR%\cache\%~2.zip" (
    echo !ESC![0;31mE:!ESC![0m Package archive not found: %~2.zip
    goto fail
)

if not exist "%WINAPT_DIR%\packages\%~2" mkdir "%WINAPT_DIR%\packages\%~2"

powershell -NoProfile -Command "try { Expand-Archive -LiteralPath '%WINAPT_DIR%\cache\%~2.zip' -DestinationPath '%WINAPT_DIR%\packages\%~2' -Force -ErrorAction Stop; exit 0 } catch { Write-Host $_.Exception.Message; exit 1 }"

if errorlevel 1 (
    echo !ESC![0;31mE:!ESC![0m Failed to extract package %~2.
    goto fail
)

set "APP_DIR=%WINAPT_DIR%\packages\%~2"
powershell -NoProfile -Command "$dir = '%APP_DIR%'; $p = [Environment]::GetEnvironmentVariable('Path','User'); $items = @($p -split ';' | Where-Object { $_ }); if ($items -notcontains $dir) { [Environment]::SetEnvironmentVariable('Path', (@($items) + $dir) -join ';', 'User') }"

if errorlevel 1 (
    echo !ESC![0;31mE:!ESC![0m Failed to update PATH.
    goto fail
)

echo Installation complete!
goto end

:remove
if "%~2"=="" (
    echo Usage: apt remove ^<package^>
    goto end
)

set "PKG_FOUND=0"

if exist "%WINAPT_DIR%\%~2" set "PKG_FOUND=1"
if exist "%WINAPT_DIR%\config\packages\%~2.bat" set "PKG_FOUND=1"

if "!PKG_FOUND!"=="0" (
    winget list --id "%~2" -e --source winget 2>nul | findstr /i /c:"%~2" >nul
    if not errorlevel 1 set "PKG_FOUND=1"
)

if "!PKG_FOUND!"=="0" (
    echo !ESC![0;31mE:!ESC![0m Package '%~2' does not exist.
    goto fail
)

echo Reading package lists... Done
timeout 0 >nul
echo Building dependency tree... Done
timeout 0 >nul
echo Reading state information... Done
timeout 1 >nul
echo The following packages will be REMOVED:
echo    %~2

set "input="
set /p "input=Do you want to continue? [Y/n] "
if /i "!input!"=="N" goto end
if not "!input!"=="" if /i not "!input!"=="Y" (
    echo Aborted.
    goto end
)

goto pkgremove

:pkgremove
fltmc >nul 2>&1
if errorlevel 1 (
    echo !ESC![0;31mE:!ESC![0m This operation requires administrative privileges.
    goto fail
)

if exist "%WINAPT_DIR%\%~2" (
    rmdir /s /q "%WINAPT_DIR%\%~2"
    if exist "%WINAPT_DIR%\%~2" (
        echo !ESC![0;31mE:!ESC![0m Failed to remove WinAPT package files.
        goto fail
    )
)

if exist "%WINAPT_DIR%\config\packages\%~2.bat" (
    echo Package %~2 has been removed.
    goto end
)

set "WINGET_LOG=%TEMP%\winapt-winget-remove.txt"
winget uninstall --id "%~2" -e --source winget >"!WINGET_LOG!" 2>&1
set "WINGET_EXIT=!errorlevel!"
type "!WINGET_LOG!"
del "!WINGET_LOG!" >nul 2>&1

if not "!WINGET_EXIT!"=="0" (
    echo !ESC![0;31mE:!ESC![0m Failed to remove package %~2.
    echo The package may require the original user scope.
    goto fail
)

echo Package %~2 has been removed.
goto end

:help
if exist "%WINAPT_DIR%\config\packages\apt\apt-help" (
    type "%WINAPT_DIR%\config\packages\apt\apt-help"
) else (
    echo WinAPT package manager
    echo.
    echo Usage:
    echo   apt update
    echo   apt install ^<package^>
    echo   apt remove ^<package^>
    echo   apt help
)
goto end

:fail
endlocal
exit /b 1

:end
endlocal
exit /b 0

:updatehdhfailed
echo !ESC![0;31mE:!ESC![0m Unable to update packages, 'updatehandler.dll' is either missing or corrupted.
goto end

:exec
if not exist "%WINAPT_DIR%\packages\%~2" echo !ESC![0;31mE:!ESC![0m Package doesen't exist in this System && goto end
"%WINAPT_DIR%"\packages\%~2\%~2.exe
goto end

:autoremove
echo Reading package lists... Done
timeout 0 >nul
echo Building dependency tree... Done
timeout 0 >nul
echo Reading state information... Done
timeout 1 >nul

set /a COUNT=0

if exist "%WINAPT_DIR%\cache\" (
    for /f "delims=" %%F in ('dir /b /a-d "%WINAPT_DIR%\cache" 2^>nul') do (
        del /f /q "%WINAPT_DIR%\cache\%%F" >nul 2>&1
        if not exist "%WINAPT_DIR%\cache\%%F" set /a COUNT+=1
    )
)

echo 0 installed, 0 to remove, !COUNT! autoremoved.
goto end
