@echo off
setlocal EnableExtensions EnableDelayedExpansion
for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"
set "WINAPT_DIR=C:\Program Files\WinAPT"
set "LANGUAGE=English"
if exist "%WINAPT_DIR%\config\language.txt" set /p "LANGUAGE="<"%WINAPT_DIR%\config\language.txt"

move "%WINAPT_DIR%\resources\libs\apt\lists\lock" "%WINAPT_DIR%\storage\framework\" >nul

if not exist "%WINAPT_DIR%\resources\libs\updatehandler.dll" (
    echo !ESC![0;91mError:!ESC![0m Unable to update packages: updatehandler.dll is missing.
    exit /b 1
)
if not exist "%WINAPT_DIR%\resources\libs\apt\lists" mkdir "%WINAPT_DIR%\resources\libs\apt\lists" >nul 2>&1
if not exist "%WINAPT_DIR%\resources\libs\apt\lists\lock" type nul > "%WINAPT_DIR%\resources\libs\apt\lists\lock"
powershell -NoProfile -Command "$p='%WINAPT_DIR%\resources\libs\apt\lists\lock'; try { $f=[IO.File]::Open($p,[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None); $f.Dispose(); exit 0 } catch { exit 1 }" >nul 2>&1

if errorlevel 1 (
    if /i "!LANGUAGE!"=="Spanish" (
        echo !ESC![0;91mError:!ESC![0m No se puede acceder al archivo de bloqueo: resources\libs\apt\lists\lock
        echo !ESC![0;91mError:!ESC![0m No se puede bloquear el directorio de listas.
    ) else if /i "!LANGUAGE!"=="Filipino" (
        echo !ESC![0;91mError:!ESC![0m Hindi mabuksan ang lock file: resources\libs\apt\lists\lock
        echo !ESC![0;91mError:!ESC![0m Hindi ma-lock ang direktoryo ng lists.
    ) else if /i "!LANGUAGE!"=="French" (
        echo !ESC![0;91mError:!ESC![0m Impossible d'ouvrir le fichier verrou: resources\libs\apt\lists\lock
        echo !ESC![0;91mError:!ESC![0m Impossible de verrouiller le dossier des listes.
    ) else (
        echo !ESC![0;91mError:!ESC![0m Could not open lock file: resources\libs\apt\lists\lock
        echo !ESC![0;91mError:!ESC![0m Unable to lock package list directory.
    )
    exit /b 1
)

if /i "!LANGUAGE!"=="Spanish" (echo Actualizando las listas de paquetes...) else if /i "!LANGUAGE!"=="Filipino" (echo Ina-update ang mga listahan ng package...) else if /i "!LANGUAGE!"=="French" (echo Mise a jour des listes de paquets...) else echo Updating package lists...
set "PKG_STAGE=%WINAPT_DIR%\config\packages.new"
set "PKG_BACKUP=%WINAPT_DIR%\config\packages.old"
if exist "!PKG_STAGE!" rmdir /s /q "!PKG_STAGE!"
if exist "!PKG_BACKUP!" rmdir /s /q "!PKG_BACKUP!"
git clone https://github.com/ghoz709playz559/packages.git "!PKG_STAGE!" 2>nul
if errorlevel 1 (
    if exist "!PKG_STAGE!" rmdir /s /q "!PKG_STAGE!"
    if /i "!LANGUAGE!"=="Spanish" (echo Error: No se pudieron descargar las listas de paquetes.) else if /i "!LANGUAGE!"=="Filipino" (echo Error: Hindi ma-download ang mga listahan ng package.) else if /i "!LANGUAGE!"=="French" (echo Erreur: Echec du telechargement des listes de paquets.) else echo Error: Failed to download package lists.
    exit /b 1
)
if not exist "!PKG_STAGE!\InstallFinish" type nul > "!PKG_STAGE!\InstallFinish"
if exist "%WINAPT_DIR%\config\packages" move "%WINAPT_DIR%\config\packages" "!PKG_BACKUP!" >nul
move "!PKG_STAGE!" "%WINAPT_DIR%\config\packages" >nul
if errorlevel 1 (
    if exist "!PKG_BACKUP!" move "!PKG_BACKUP!" "%WINAPT_DIR%\config\packages" >nul
    if /i "!LANGUAGE!"=="Spanish" (echo Error: No se pudieron activar las listas descargadas.) else if /i "!LANGUAGE!"=="Filipino" (echo Error: Hindi ma-activate ang na-download na mga listahan.) else if /i "!LANGUAGE!"=="French" (echo Erreur: Impossible d'activer les listes telechargees.) else echo Error: Could not activate downloaded package lists.
    exit /b 1
)
if exist "!PKG_BACKUP!" rmdir /s /q "!PKG_BACKUP!"
if /i "!LANGUAGE!"=="Spanish" (
    echo Leyendo listas de paquetes... Hecho
    echo Creando arbol de dependencias... Hecho
    echo Leyendo informacion del estado... Hecho
    echo Actualizacion completada.
) else if /i "!LANGUAGE!"=="Filipino" (
    echo Binabasa ang mga listahan ng package... Tapos na
    echo Binubuo ang dependency tree... Tapos na
    echo Binabasa ang impormasyon ng estado... Tapos na
    echo Tapos na ang pag-update.
) else if /i "!LANGUAGE!"=="French" (
    echo Lecture des listes de paquets... Termine
    echo Construction de l'arbre des dependances... Terminee
    echo Lecture des informations d'etat... Terminee
    echo Mise a jour terminee.
) else (
    echo Reading package lists... Done
    echo Building dependency tree... Done
    echo Reading state information... Done
    echo Update complete!
)
if not exist "%WINAPT_DIR%\storage\framework" mkdir "%WINAPT_DIR%\storage\framework" >nul 2>&1
echo Update Complete at %DATE% %TIME%>"%WINAPT_DIR%\storage\framework\UpdateFinish"
move "%WINAPT_DIR%\storage\framework\lock" "%WINAPT_DIR%\resources\libs\apt\lists\" >nul
exit /b 0
