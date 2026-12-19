@echo off
setlocal EnableExtensions
cd /d "%~dp0"

set "PY_CMD="
py -3 -c "import pymobiledevice3" >nul 2>nul
if not errorlevel 1 set "PY_CMD=py -3"
if not defined PY_CMD (
  python -c "import pymobiledevice3" >nul 2>nul
  if not errorlevel 1 set "PY_CMD=python"
)
if not defined PY_CMD (
  python3 -c "import pymobiledevice3" >nul 2>nul
  if not errorlevel 1 set "PY_CMD=python3"
)

if not defined PY_CMD (
  echo Python with pymobiledevice3 was not found.
  echo   python -m pip install -r requirements.txt
  exit /b 1
)

set "PYTHONIOENCODING=utf-8"
%PY_CMD% "%~dp0main.py" %*
exit /b %ERRORLEVEL%
