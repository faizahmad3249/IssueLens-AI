ISSUELENS AI - WINDOWS AUTOMATIC SETUP
======================================

WHAT THIS DOES
--------------
Install-and-Run.bat performs the first-time setup on a Windows PC:
- Installs Python 3.12 using winget if it is missing.
- Installs Ollama using winget if it is missing.
- Creates a project-local .venv folder.
- Installs packages from requirements.txt.
- Starts Ollama and downloads the Gemma 3 4B model.
- Starts the Streamlit application.

After setup, double-click Start-IssueLens.bat each time you want to use the app.

IMPORTANT
---------
1. Extract these files into the SAME folder as app.py and requirements.txt.
2. Windows 10/11 and winget (App Installer) are required for automatic installation.
3. Internet is required for the first setup and for fetching GitHub issue data.
4. Gemma 3 4B is a large model download. Allow several GB of free disk space;
   model storage is managed by Ollama under your Windows user profile, not inside
   this project ZIP.
5. The target computer needs enough RAM/compatible hardware for Gemma 3 4B.
   Inference speed depends on the computer.
6. This is an automatic setup/launcher, not a self-contained single EXE.
   Python, Ollama and the model are installed once on the target computer.
7. Do not delete the .venv folder after setup. If you delete it, run
   Install-and-Run.bat again.

REPOSITORY
----------
https://github.com/faizahmad3249/IssueLens-AI

TROUBLESHOOTING
---------------
- If Python was just installed, close the window and run Install-and-Run.bat again.
- If Ollama was just installed, close the window and run Install-and-Run.bat again.
- If winget is missing, install/update "App Installer" from Microsoft Store.
- If the model download fails, check internet/disk space and run Install-and-Run.bat again.
- To stop the app, press Ctrl+C in its terminal window.
