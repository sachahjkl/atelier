@echo off
:: Shortcut: build.bat [--release] builds tools\ateliertool and forwards to ateliertool build.
cd /D "%~dp0"
if not exist build mkdir build
formula --collection gt=ext/gui_toolkit/src --out build build tools\ateliertool\build.fm
if errorlevel 1 exit /b %errorlevel%
build\ateliertool.exe build %*
