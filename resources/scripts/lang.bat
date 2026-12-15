@echo off
setlocal EnableExtensions
set "WINAPT_DIR=C:\Program Files\WinAPT"

if /i "%~1"=="list" (
    echo Available languages / Idiomas disponibles / Mga available na wika / Langues disponibles:
    echo   English
    echo   Filipino
    echo   Spanish
    echo   French
    exit /b 0
)

if "%~1"=="" (
    echo Usage: apt lang ^<language^> ^| list
    exit /b 0
)

if /i not "%~1"=="English" if /i not "%~1"=="Filipino" if /i not "%~1"=="Spanish" if /i not "%~1"=="French" (
    echo Error: Unsupported language '%~1'. Run 'apt lang list'.
    exit /b 1
)

if not exist "%WINAPT_DIR%\config" mkdir "%WINAPT_DIR%\config" >nul 2>&1
>"%WINAPT_DIR%\config\language.txt" echo %~1
if errorlevel 1 (
    echo Error: Could not save language preference.
    exit /b 1
)
if /i "%~1"=="Spanish" (echo Idioma cambiado a Espanol.) else if /i "%~1"=="Filipino" (echo Binago ang wika sa Filipino.) else if /i "%~1"=="French" (echo Langue changee en francais.) else echo Language set to English.
exit /b 0
