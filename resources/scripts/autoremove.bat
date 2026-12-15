@echo off
setlocal EnableExtensions EnableDelayedExpansion
for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"
set "WINAPT_DIR=C:\Program Files\WinAPT"
set "LANGUAGE=English"
if exist "%WINAPT_DIR%\config\language.txt" set /p "LANGUAGE="<"%WINAPT_DIR%\config\language.txt"

if not exist "%WINAPT_DIR%\resources\libs\apt\lists" mkdir "%WINAPT_DIR%\resources\libs\apt\lists" >nul 2>&1
if not exist "%WINAPT_DIR%\resources\libs\apt\lists\lock" type nul > "%WINAPT_DIR%\resources\libs\apt\lists\lock"
powershell -NoProfile -Command "$p='%WINAPT_DIR%\resources\libs\apt\lists\lock'; try { $f=[IO.File]::Open($p,[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None); $f.Dispose(); exit 0 } catch { exit 1 }" >nul 2>&1
if errorlevel 1 (
    if /i "!LANGUAGE!"=="Spanish" (echo Error: No se puede acceder al archivo de bloqueo de listas.) else if /i "!LANGUAGE!"=="Filipino" (echo Error: Hindi mabuksan ang lock file ng lists.) else if /i "!LANGUAGE!"=="French" (echo Erreur: Impossible d'acceder au fichier verrou des listes.) else echo Error: Could not access the package list lock file.
    exit /b 1
)

set /a COUNT=0
if exist "%WINAPT_DIR%\cache" (
    for /f "delims=" %%F in ('dir /b /a-d "%WINAPT_DIR%\cache" 2^>nul') do (
        del /f /q "%WINAPT_DIR%\cache\%%F" >nul 2>&1
        if not exist "%WINAPT_DIR%\cache\%%F" set /a COUNT+=1
    )
)

if /i "!LANGUAGE!"=="Spanish" (
    timeout 0 >nul
    echo Leyendo listas de paquetes... Hecho
    timeout 0 >nul
    echo Creando arbol de dependencias... Hecho
    timeout 0 >nul
    echo Leyendo informacion del estado... Hecho
    timeout 0 >nul
    echo 0 instalados, 0 para eliminar, !COUNT! eliminados automaticamente.
) else if /i "!LANGUAGE!"=="Filipino" (
    timeout 0 >nul
    echo Binabasa ang mga listahan ng package... Tapos na
    timeout 0 >nul
    echo Binubuo ang dependency tree... Tapos na
    timeout 0 >nul
    echo Binabasa ang impormasyon ng estado... Tapos na
    timeout 0 >nul
    echo 0 naka-install, 0 aalisin, !COUNT! awtomatikong inalis.
) else if /i "!LANGUAGE!"=="French" (
    timeout 0 >nul
    echo Lecture des listes de paquets... Termine
    timeout 0 >nul
    echo Construction de l'arbre des dependances... Terminee
    timeout 0 >nul
    echo Lecture des informations d'etat... Terminee
    timeout 0 >nul
    echo 0 installe, 0 a supprimer, !COUNT! supprime automatiquement.
) else (
    timeout 0 >nul
    echo Reading package lists... Done
    timeout 0 >nul
    echo Building dependency tree... Done
    timeout 0 >nul
    echo Reading state information... Done
    timeout 0 >nul
    echo 0 installed, 0 to remove, !COUNT! autoremoved.
)
exit /b 0
