@echo off
rem Duplicate scan (report only). Double-click to run.
setlocal
call "%~dp0config.bat"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0find_duplicates.ps1" -Library "%LIBRARY%"
pause
