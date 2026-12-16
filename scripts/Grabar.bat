@echo off
setlocal
set /p "PROJECT=Carpeta del firmware original: "
cd /d "%PROJECT%" || exit /b 1
if not exist platformio.ini (echo Falta platformio.ini & pause & exit /b 1)
findstr /l /c:"[env:s3-oled-16mb-opi]" platformio.ini >nul || (echo Falta perfil OPI & pause & exit /b 1)
python -m platformio device list
set /p "PORT=Puerto COM: "
if not defined PORT exit /b 1
choice /m "Confirmar grabacion"
if errorlevel 2 exit /b 1
python -m platformio run -e s3-oled-16mb-opi -t upload --upload-port %PORT%
set "RC=%ERRORLEVEL%"
pause
exit /b %RC%
