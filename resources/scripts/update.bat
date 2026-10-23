@echo off

echo Updating package lists...
if exist "config\packages" rmdir /s /q "config\packages"
git clone https://github.com/ghoz709playz559/packages.git "config\packages" 2>nul
if errorlevel 1 (
    echo !ESC![0;31mE:!ESC![0m Failed to download package lists.
    goto fail
)
if not exist "config\packages\InstallFinish" type nul > "config\packages\InstallFinish"
echo Reading package lists... Done
echo Building dependency tree... Done
echo Reading state information... Done
echo Update complete!