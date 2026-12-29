@echo off
setlocal
set "engine=%USERPROFILE%\Desktop\Godot_v4.7.2-stable_win64.exe"
if not exist "%engine%" set "engine=%~dp0tools\godot\Godot_v4.7.2-stable_win64.exe"
if not exist "%engine%" (
    echo Serve Godot 4.7.2. Apri prototipi\cerchio\project.godot con Godot e premi F5.
    pause
    exit /b 1
)
start "" "%engine%" --path "%~dp0prototipi\cerchio"
