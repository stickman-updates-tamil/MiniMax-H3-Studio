@echo off
title MiniMax H3 Studio
cd /d "%~dp0app"
rem Cloud-only setup: always use its own small Python, even if a ComfyUI folder is on this PC
if not exist "%~dp0cloud_only.txt" goto find
set "PY=%~dp0..\H3_python\python.exe"
if exist "%PY%" goto check
:find
set "PY=%H3_COMFY_DIR%\python_embeded\python.exe"
if not exist "%PY%" set "PY=%~dp0..\ComfyUI_windows_portable\python_embeded\python.exe"
if not exist "%PY%" set "PY=C:\AI\ComfyUI_windows_portable\python_embeded\python.exe"
if not exist "%PY%" set "PY=%USERPROFILE%\AI\ComfyUI_windows_portable\python_embeded\python.exe"
if not exist "%PY%" set "PY=%~dp0..\H3_python\python.exe"
if exist "%PY%" goto check
echo H3 Studio is not installed yet. Run "1 - Setup (first time only).bat" first.
pause
exit /b
:check
"%PY%" -s -c "import PIL, imageio_ffmpeg, websocket" >nul 2>nul
if not errorlevel 1 goto run
echo Some app packages are missing. Installing them now (1-3 min, needs internet) ...
"%PY%" -s -m pip install --disable-pip-version-check --no-warn-script-location -q websocket-client imageio-ffmpeg pillow
"%PY%" -s -c "import PIL, imageio_ffmpeg, websocket"
if not errorlevel 1 goto run
echo.
echo The app packages could not be installed. Check the internet and run "1 - Setup (first time only).bat" again.
pause
exit /b
:run
"%PY%" -s server.py %*
pause
