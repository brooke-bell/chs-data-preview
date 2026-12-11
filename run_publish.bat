@echo off
rem Builds the CalHeatScore KML site and pushes it to GitHub Pages.
rem Task Scheduler runs this file; edit the settings below if anything changes.

rem Work in this file's folder. pushd (not cd) also works when the folder is on a 
rem network path such as \\server\share, which is how Task Scheduler sees a network drive.
pushd "%~dp0"
if errorlevel 1 exit /b 8

rem Python environment to run the script with: the python.exe inside it.
rem Default: a virtual environment named "venv" in this folder (see SETUP.md).
rem To use another environment, replace the path, for example:
rem   set "PYTHON=D:\envs\calheatscore\Scripts\python.exe"
set "PYTHON=%~dp0venv\Scripts\python.exe"

if exist "%PYTHON%" goto run
echo %date% %time% ERROR Python not found at "%PYTHON%">> publish.log
popd
exit /b 9

:run
"%PYTHON%" publish_calheatscore_kml.py ^
  --web-root site ^
  --github-repo brooke-bell/chs-data-preview ^
  --github-branch gh-pages ^
  --github-token-file github_token.txt ^
  --log-file publish.log
set "RESULT=%ERRORLEVEL%"
popd
exit /b %RESULT%