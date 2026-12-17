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

set "VERSION=1.0.1"
set "ver="

if exist "%WINAPT_DIR%\config\packages\aptver" (
    set /p "ver="<"%WINAPT_DIR%\config\packages\aptver"
)

if not "%ver%"=="%VERSION%" echo A new version of WinAPT has been released. Update now by running 'apt upgrade'


if not exist "%WINAPT_DIR%\resources\libs\apt\lists\lock" goto aptunlocked
if not exist "%WINAPT_DIR%\resources\libs\dpkg\lock-frontend" goto dpkgunlocked

if not exist "packages" mkdir packages
if not exist "%WINAPT_DIR%\cache" mkdir "%WINAPT_DIR%\cache" >nul

if "%~1"=="" goto help
if /i "%~1"=="update" goto update
if /i "%~1"=="install" goto install
if /i "%~1"=="remove" goto remove
if /i "%~1"=="help" goto help
if /i "%~1"=="shell" goto shell
if /i "%~1"=="exec" goto exec
if /i "%~1"=="autoremove" goto autoremove
if /i "%~1"=="lang" goto lang
if /i "%~1"=="-v" goto version
if /i "%~1"=="--version" goto version
if /i "%~1"=="upgrade" goto upgrade

echo !ESC![0;91mError:!ESC![0m Invalid operation %~1
goto fail

:shell
if exist "%WINAPT_DIR%\config\packages\shell.bat" (
    call "%WINAPT_DIR%\config\packages\shell.bat"
    echo Bye.
    goto end
) else (
    echo !ESC![0;91mError:!ESC![0m Invalid operation %~1
    goto end
)

:update
net session >nul 2>&1
if not %errorlevel% == 0 (
    echo !ESC![0;91mError:!ESC![0m Could not open lock file /resources/lib/dpkg/lock-frontend - open [13: Permission denied]
    echo !ESC![0;91mError:!ESC![0m Unable to acquire the dpkg frontend lock [/resources/lib/dpkg/lock-frondend] are you root?
    goto fail
)
if not exist "%WINAPT_DIR%\resources\scripts\update.bat" (
    echo !ESC![0;91mError:!ESC![0m Update helper is missing: resources\scripts\update.bat
    goto fail
)
call "%WINAPT_DIR%\resources\scripts\update.bat"
if errorlevel 1 goto fail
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
    echo !ESC![0;91mError:!ESC![0m No packages initialize. Please run 'apt update' first.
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
goto pkgwininstall

:pkgwininstall
set "WINGET_LOG=%TEMP%\winapt-winget-output.txt"
move "%WINAPT_DIR%\resources\libs\dpkg\lock-frontend" "%WINAPT_DIR%\storage\framework\" >nul
winget install --id "%~2" -e --location "%WINAPT_DIR%\packages\%~2" >"!WINGET_LOG!" 2>&1
set "WINGET_EXIT=!errorlevel!"

findstr /c:"No package found matching input criteria." "!WINGET_LOG!" >nul
if not errorlevel 1 (
    echo !ESC![0;91mError:!ESC![0m Unable to locate package %~2
    move "%WINAPT_DIR%\storage\framework\lock-frontend" "%WINAPT_DIR%\resources\libs\dpkg\" >nul
    del "!WINGET_LOG!" >nul 2>&1
    goto fail
)

type "!WINGET_LOG!"
del "!WINGET_LOG!" >nul 2>&1

if not "!WINGET_EXIT!"=="0" (
    echo !ESC![0;91mError:!ESC![0m Failed to install package %~2. Package may be already present or You don't have a internet connection
    move "%WINAPT_DIR%\storage\framework\lock-frontend" "%WINAPT_DIR%\resources\libs\dpkg\" >nul
    goto fail
)
move "%WINAPT_DIR%\storage\framework\lock-frontend" "%WINAPT_DIR%\resources\libs\dpkg\" >nul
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
net session >nul 2>&1
if not %errorlevel% == 0 (
    echo !ESC![0;91mError:!ESC![0m Could not open lock file /resources/lib/dpkg/lock-frontend - open [13: Permission denied]
    echo !ESC![0;91mError:!ESC![0m Unable to acquire the dpkg frontend lock [/resources/lib/dpkg/lock-frondend] are you root?
    goto fail
)

move "%WINAPT_DIR%\resources\libs\dpkg\lock-frontend" "%WINAPT_DIR%\storage\framework\" >nul
call "%WINAPT_DIR%\config\packages\%~2.bat"
if exist "%WINAPT_DIR%\cache\%~2\contents\NoInstallation" (
    rmdir /s /q "%WINAPT_DIR%\cache\%~2" >nul
    move "%WINAPT_DIR%\storage\framework\lock-frontend" "%WINAPT_DIR%\resources\libs\dpkg\" >nul
    goto end
)
if errorlevel 1 (
    echo !ESC![0;91mError:!ESC![0m Package preparation failed: %~2
    move "%WINAPT_DIR%\storage\framework\lock-frontend" "%WINAPT_DIR%\resources\libs\dpkg\" >nul
    goto fail
)

if not exist "%WINAPT_DIR%\cache\%~2.zip" (
    echo !ESC![0;91mError:!ESC![0m Package archive not found: %~2.zip
    move "%WINAPT_DIR%\storage\framework\lock-frontend" "%WINAPT_DIR%\resources\libs\dpkg\" >nul
    goto fail
)

"%WINAPT_DIR%\bin\7z.exe" x "%WINAPT_DIR%\cache\%~2.zip" -o"%WINAPT_DIR%\packages\%~2" -y

if errorlevel 1 (
    echo !ESC![0;91mError:!ESC![0m Failed to extract package %~2.
    move "%WINAPT_DIR%\storage\framework\lock-frontend" "%WINAPT_DIR%\resources\libs\dpkg\" >nul
    goto fail
)

set "APP_DIR=%WINAPT_DIR%\packages\%~2"
powershell -NoProfile -Command "$dir = '%APP_DIR%'; $p = [Environment]::GetEnvironmentVariable('Path','User'); $items = @($p -split ';' | Where-Object { $_ }); if ($items -notcontains $dir) { [Environment]::SetEnvironmentVariable('Path', (@($items) + $dir) -join ';', 'User') }"

if errorlevel 1 (
    echo !ESC![0;91mError:!ESC![0m Failed to update PATH.
    move "%WINAPT_DIR%\storage\framework\lock-frontend" "%WINAPT_DIR%\resources\libs\dpkg\" >nul
    goto fail
)

move "%WINAPT_DIR%\storage\framework\lock-frontend" "%WINAPT_DIR%\resources\libs\dpkg\" >nul
echo Installation complete!
goto end

:remove
if "%~2"=="" (
    echo Usage: apt remove ^<package^>
    goto end
)

set "PKG_FOUND=0"

if exist "%WINAPT_DIR%\packages\%~2" set "PKG_FOUND=1"
if exist "%WINAPT_DIR%\config\packages\%~2.bat" set "PKG_FOUND=1"

if "!PKG_FOUND!"=="0" (
    winget list --id "%~2" -e --source winget 2>nul | findstr /i /c:"%~2" >nul
    if not errorlevel 1 set "PKG_FOUND=1"
)

if "!PKG_FOUND!"=="0" (
    echo !ESC![0;91mError:!ESC![0m Package '%~2' does not exist.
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
    echo !ESC![0;91mError:!ESC![0m Could not open lock file /resources/lib/dpkg/lock-frontend - open [13: Permission denied]
    echo !ESC![0;91mError:!ESC![0m Unable to acquire the dpkg frontend lock [/resources/lib/dpkg/lock-frondend], are you root?
    goto fail
)

move "%WINAPT_DIR%\resources\libs\dpkg\lock-frontend" "%WINAPT_DIR%\storage\framework\" >nul
if exist "%WINAPT_DIR%\packages\%~2" (
    rmdir /s /q "%WINAPT_DIR%\packages\%~2"
    if exist "%WINAPT_DIR%\packages\%~2" (
        echo !ESC![0;91mError:!ESC![0m Failed to remove WinAPT package files.
        move "%WINAPT_DIR%\storage\framework\lock-frontend" "%WINAPT_DIR%\resources\libs\dpkg\" >nul
        goto fail
    )
)

if exist "%WINAPT_DIR%\config\packages\%~2.bat" (
    echo Package %~2 has been removed.
    move "%WINAPT_DIR%\storage\framework\lock-frontend" "%WINAPT_DIR%\resources\libs\dpkg\" >nul
    goto end
)

set "WINGET_LOG=%TEMP%\winapt-winget-remove.txt"
move "%WINAPT_DIR%\resources\libs\dpkg\lock-frontend" "%WINAPT_DIR%\storage\framework\" >nul
winget uninstall --id "%~2" -e --source winget >"!WINGET_LOG!" 2>&1
set "WINGET_EXIT=!errorlevel!"
type "!WINGET_LOG!"
del "!WINGET_LOG!" >nul 2>&1

if not "!WINGET_EXIT!"=="0" (
    echo !ESC![0;91mError:!ESC![0m Failed to remove package %~2.
    move "%WINAPT_DIR%\storage\framework\lock-frontend" "%WINAPT_DIR%\resources\libs\dpkg\" >nul
    echo The package may require the original user scope.
    goto fail
)

move "%WINAPT_DIR%\storage\framework\lock-frontend" "%WINAPT_DIR%\resources\libs\dpkg\" >nul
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
    echo   apt autoremove
    echo   apt lang ^<language^> ^| list
    echo   apt help
)
goto end

:fail
endlocal
exit /b 1

:end
endlocal
exit /b 0

:exec
if not exist "%WINAPT_DIR%\packages\%~2" echo !ESC![0;91mError:!ESC![0m Package doesen't exist in this System && goto end
"%WINAPT_DIR%"\packages\%~2\%~2.exe
goto end

:autoremove
net session >nul 2>&1
if not %errorlevel% == 0 (
    echo !ESC![0;91mError:!ESC![0m Could not open lock file /resources/lib/dpkg/lock-frontend - open [13: Permission denied]
    echo !ESC![0;91mError:!ESC![0m Unable to acquire the dpkg frontend lock [/resources/lib/dpkg/lock-frondend] are you root?
    goto fail
)
if not exist "%WINAPT_DIR%\resources\scripts\autoremove.bat" (
    echo !ESC![0;91mError:!ESC![0m Autoremove helper is missing: resources\scripts\autoremove.bat
    goto fail
)
call "%WINAPT_DIR%\resources\scripts\autoremove.bat"
if errorlevel 1 goto fail
goto end

:lang
if not exist "%WINAPT_DIR%\resources\scripts\lang.bat" (
    echo !ESC![0;91mError:!ESC![0m Language command helper is missing: resources\scripts\lang.bat
    goto fail
)
call "%WINAPT_DIR%\resources\scripts\lang.bat" "%~2"
if errorlevel 1 goto fail
goto end

:version
type "%WINAPT_DIR%"\config\packages\apt\version
goto end

:aptunlocked
echo !ESC![0;91mError:!ESC![0m dpkg was interrupted, you must manually run 'dpkg --configure -a' to correct the problem.
goto end

:dpkgunlocked
echo !ESC![0;91mError:!ESC![0m dpkg was interrupted, you must manually run 'dpkg --configure -a' to correct the problem.
goto end

:upgrade
if "%ver%"=="%VERSION%" goto aptalready
echo Upgrading WinAPT...
start "" config\packages\aptupgrade.bat

:aptalready
echo WinAPT is already the newest version (%VERSION%).
goto end