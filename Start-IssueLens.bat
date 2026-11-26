@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title IssueLens AI

if not exist "app.py" (
  echo ERROR: app.py was not found. Keep this launcher beside app.py.
  pause
  exit /b 1
)
if not exist ".venv\Scripts\python.exe" (
  echo First-time setup has not been completed.
  echo Run Install-and-Run.bat first.
  pause
  exit /b 1
)

set "OLLAMA_EXE="
for /f "delims=" %%I in ('where ollama 2^>nul') do if not defined OLLAMA_EXE set "OLLAMA_EXE=%%I"
if not defined OLLAMA_EXE if exist "%LOCALAPPDATA%\Programs\Ollama\ollama.exe" set "OLLAMA_EXE=%LOCALAPPDATA%\Programs\Ollama\ollama.exe"
if not defined OLLAMA_EXE (
  echo Ollama was not found. Run Install-and-Run.bat to repair the setup.
  pause
  exit /b 1
)
for %%I in ("%OLLAMA_EXE%") do set "OLLAMA_DIR=%%~dpI"
set "PATH=%OLLAMA_DIR%;%PATH%"

powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Invoke-WebRequest -UseBasicParsing http://localhost:11434/api/tags -TimeoutSec 3 ^| Out-Null; exit 0 } catch { exit 1 }"
if errorlevel 1 (
  echo Starting Ollama...
  start "Ollama service" /min "%OLLAMA_EXE%" serve
  timeout /t 8 /nobreak >nul
)

"%OLLAMA_EXE%" list | findstr /I "gemma3:4b" >nul
if errorlevel 1 (
  echo Gemma 3 4B is missing. Downloading it now...
  "%OLLAMA_EXE%" pull gemma3:4b
  if errorlevel 1 (
    echo Could not download Gemma. Check internet and disk space.
    pause
    exit /b 1
  )
)

call ".venv\Scripts\activate.bat"
python -m streamlit run app.py
echo.
echo IssueLens has stopped.
pause
