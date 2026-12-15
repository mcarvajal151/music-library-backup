@echo off
rem ============================================================
rem  WEEKLY INCREMENTAL BACKUP: Library -> Drive A
rem  Copies only new or changed files. Run by Task Scheduler (Sunday night)
rem  or by double-clicking this file.
rem
rem  Two logs are written to the "logs" folder next to this script:
rem    weekly_YYYY-MM-DD.log           what the script did (start, settings, result)
rem    weekly_YYYY-MM-DD_robocopy.log  every file copied/skipped (Unicode, open in VS Code)
rem ============================================================
setlocal
call "%~dp0config.bat"

if not exist "%LOGDIR%" mkdir "%LOGDIR%"
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd"') do set "STAMP=%%i"
set "LOG=%LOGDIR%\weekly_%STAMP%.log"
set "DETAIL=%LOGDIR%\weekly_%STAMP%_robocopy.log"

call :log "=== WEEKLY BACKUP START ==="
call :log "Source (library): %LIBRARY%"
call :log "Target (drive A): %DRIVE_A%\Current"
call :log "Settings: DRYRUN=%DRYRUN% MIRROR=%MIRROR%"

if not exist "%LIBRARY%\" (
    call :log "ERROR: Library folder not found. Nothing was backed up."
    exit /b 1
)
if not exist "%DRIVE_A:~0,3%" (
    call :log "ERROR: Backup drive A is not connected. Nothing was backed up."
    exit /b 2
)

set "OPTS=/E /COPY:DAT /DCOPY:DAT /R:2 /W:5 /FFT /XJ /MT:4 /NP"
set "EXCLUDES=/XF .DS_Store ._* Thumbs.db desktop.ini /XD $RECYCLE.BIN "System Volume Information""
if "%MIRROR%"=="1" set "OPTS=%OPTS% /PURGE"
if "%DRYRUN%"=="1" set "OPTS=%OPTS% /L"

robocopy "%LIBRARY%" "%DRIVE_A%\Current" %OPTS% %EXCLUDES% /UNILOG+:"%DETAIL%" /TEE
set "RC=%ERRORLEVEL%"

call :log "Robocopy finished with code %RC% (file-by-file detail: %DETAIL%)"
call :decode %RC% %MIRROR%

if %RC% GEQ 8 (
    call :log "RESULT: FAILED. See the detail log."
    exit /b %RC%
)
if "%DRYRUN%"=="1" (call :log "RESULT: OK - DRY RUN, nothing was copied.") else (call :log "RESULT: OK")
call :log "=== WEEKLY BACKUP END ==="
exit /b 0

:log
set "NOW=%TIME: =0%"
>>"%LOG%" echo [%STAMP% %NOW:~0,8%] %~1
echo [%STAMP% %NOW:~0,8%] %~1
exit /b 0

:decode
rem Robocopy exit code is a sum: 1 = files copied, 2 = extra files in target, 4 = mismatches, 8 = failures.
set /a "B1=%1&1", "B2=%1&2", "B4=%1&4", "B8=%1&8"
if %1==0 call :log "  - Nothing to copy: the backup was already up to date."
if %B1%==1 call :log "  - Files were copied (new or changed files found)."
if %B2%==2 if "%2"=="1" if "%DRYRUN%"=="1" call :log "  - Extra files in the backup that are not in the library WOULD be removed (MIRROR=1, dry run: nothing deleted)."
if %B2%==2 if "%2"=="1" if not "%DRYRUN%"=="1" call :log "  - Extra files in the backup that are not in the library were REMOVED (MIRROR=1)."
if %B2%==2 if not "%2"=="1" call :log "  - Extra files in the backup that are not in the library were KEPT, not deleted (MIRROR=0)."
if %B4%==4 call :log "  - Mismatched files or folders were detected."
if %B8%==8 call :log "  - Some files FAILED to copy."
exit /b 0
