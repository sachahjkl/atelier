@echo off
rem Shortcut: build.bat [release] is ateliertool build.
rem Every other step: build\ateliertool.exe <command> (help lists them).
cd /d "%~dp0"
if not exist build mkdir build
formula build --emit-obj --target windows --collection trame=ext/gui_toolkit/src --collection vendor=ext/gui_toolkit/vendor tools\ateliertool -o build\ateliertool.obj
if errorlevel 1 exit /b 1
lld-link build\ateliertool.obj kernel32.lib user32.lib advapi32.lib shell32.lib ws2_32.lib bcrypt.lib ole32.lib winhttp.lib /SUBSYSTEM:CONSOLE /OUT:build\ateliertool.exe
if errorlevel 1 exit /b 1
del /q build\ateliertool.obj
build\ateliertool.exe build %*
