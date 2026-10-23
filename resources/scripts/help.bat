@echo off
for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"

if exist "config\packages\apt\apt-help" (
    type "config\packages\apt\apt-help"
) else (
    echo WinAPT package manager
    echo.
    echo Usage:
    echo   apt update
    echo   apt install ^<package^>
    echo   apt remove ^<package^>
    echo   apt help
)