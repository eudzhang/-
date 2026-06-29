@echo off
set "GODOT_EXE=D:\Godot\Godot_v4.3-stable_win64.exe\Godot_v4.3-stable_win64.exe"
set "PROJECT_DIR=%~dp0"

if not exist "%GODOT_EXE%" (
  echo Godot executable was not found:
  echo %GODOT_EXE%
  pause
  exit /b 1
)

start "" "%GODOT_EXE%" --path "%PROJECT_DIR%"
