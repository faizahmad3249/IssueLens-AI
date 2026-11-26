@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title IssueLens AI - First-time setup

echo.
echo ============================================
echo          ISSUE LENS AI - SETUP
echo ============================================
echo This setup installs Python 3.12, Ollama,
echo the app dependencies, and Gemma 3 4B.
echo Internet is required for the first setup.
echo.

if not exist "app.py" (
  echo ERROR: app.py was not found.
  echo Extract this setup into the same folder as app.py and requirements.txt.
  pause
  exit /b 1
)
if not exist "requirements.txt" (
  echo ERROR: requirements.txt was not found.
  pause
  exit /b 1
)

where winget >nul 2>&1
if errorlevel 1 (
  echo ERROR: Windows Package Manager winget was not found.
  echo Install or update "App Installer" from Microsoft Store, then run this file again.
  pause
  exit /b 1
)

py -3.12 --version >nul 2>&1
if errorlevel 1 (
  echo Installing Python 3.12...
  winget install -e --id Python.Python.3.12 --scope user --silent --accept-package-agreements --accept-source-agreements
  if errorlevel 1 (
    echo Python installation did not complete. Install Python 3.12 manually and retry.
    pause
    exit /b 1
  )
  echo.
  echo Python was installed. Close this window and run Install-and-Run.bat again
  echo so Windows can refresh the Python command path.
  pause
  exit /b 0
)

set "OLLAMA_EXE="
for /f "delims=" %%I in ('where ollama 2^>nul') do if not defined OLLAMA_EXE set "OLLAMA_EXE=%%I"
if not defined OLLAMA_EXE if exist "%LOCALAPPDATA%\Programs\Ollama\ollama.exe" set "OLLAMA_EXE=%LOCALAPPDATA%\Programs\Ollama\ollama.exe"

if not defined OLLAMA_EXE (
  echo Installing Ollama...
  winget install -e --id Ollama.Ollama --scope user --silent --accept-package-agreements --accept-source-agreements
  if errorlevel 1 (
    echo Ollama installation did not complete. Install it from https://ollama.com/download/windows and retry.
    pause
    exit /b 1
  )
  if exist "%LOCALAPPDATA%\Programs\Ollama\ollama.exe" set "OLLAMA_EXE=%LOCALAPPDATA%\Programs\Ollama\ollama.exe"
  if not defined OLLAMA_EXE (
    echo Ollama was installed. Close this window and run Install-and-Run.bat again.
    pause
    exit /b 0
  )
)

for %%I in ("%OLLAMA_EXE%") do set "OLLAMA_DIR=%%~dpI"
set "PATH=%OLLAMA_DIR%;%PATH%"

if not exist ".venv\Scripts\python.exe" (
  echo Creating the app's private Python environment...
  py -3.12 -m venv .venv
  if errorlevel 1 (
    echo Could not create the virtual environment.
    pause
    exit /b 1
  )
)

call ".venv\Scripts\activate.bat"
echo.
echo Installing/updating Python packages...
python -m pip install --upgrade pip
if errorlevel 1 goto FAILED
python -m pip install -r requirements.txt
if errorlevel 1 goto FAILED

echo.
echo Checking Ollama service...
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Invoke-WebRequest -UseBasicParsing http://localhost:11434/api/tags -TimeoutSec 3 ^| Out-Null; exit 0 } catch { exit 1 }"
if errorlevel 1 (
  echo Starting Ollama...
  start "Ollama service" /min "%OLLAMA_EXE%" serve
  timeout /t 8 /nobreak >nul
)

echo.
echo Downloading/checking Gemma 3 4B. This is a large download and may take time...
"%OLLAMA_EXE%" pull gemma3:4b
if errorlevel 1 goto FAILED

echo.
echo Setup complete. Starting IssueLens AI...
python -m streamlit run app.py
goto END

:FAILED
echo.
echo SETUP FAILED. Check the message above, internet connection, and available disk space.
pause
exit /b 1

:END
echo.
echo IssueLens has stopped. Close this window when finished.
pause
