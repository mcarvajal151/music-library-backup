@echo off
rem ============================================================
rem  MONTHLY FULL BACKUP: Library -> Drive B (separate drive)
rem  Creates a new dated folder each run, e.g. Full_2026-11-01.
rem  Plug drive B in before the 1st of the month; unplug and store it afterwards.
rem  Old Full_ folders are never deleted automatically: remove old ones by hand
rem  when the drive fills up (keep at least the last 2-3).
rem
rem  Two logs are written to the "logs" folder next to this script:
rem    monthly_YYYY-MM-DD.log           what the script did (start, settings, verify, result)
rem    monthly_YYYY-MM-DD_robocopy.log  every file copied (Unicode, open in VS Code)
rem ============================================================
setlocal
call "%~dp0config.bat"

if not exist "%LOGDIR%" mkdir "%LOGDIR%"
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd"') do set "STAMP=%%i"
set "LOG=%LOGDIR%\monthly_%STAMP%.log"
set "DETAIL=%LOGDIR%\monthly_%STAMP%_robocopy.log"
set "DEST=%DRIVE_B%\Full_%STAMP%"

call :log "=== MONTHLY FULL BACKUP START ==="
call :log "Source (library): %LIBRARY%"
call :log "Target (drive B): %DEST%"
call :log "Settings: DRYRUN=%DRYRUN%"

if not exist "%LIBRARY%\" (
    call :log "ERROR: Library folder not found. Nothing was backed up."
    exit /b 1
)
if not exist "%DRIVE_B:~0,3%" (
    call :log "ERROR: Backup drive B is not connected. Plug it in and run this again."
    exit /b 2
)

set "OPTS=/E /COPY:DAT /DCOPY:DAT /R:2 /W:5 /FFT /XJ /MT:4 /NP"
set "EXCLUDES=/XF .DS_Store ._* Thumbs.db desktop.ini /XD $RECYCLE.BIN "System Volume Information""
if "%DRYRUN%"=="1" set "OPTS=%OPTS% /L"

robocopy "%LIBRARY%" "%DEST%" %OPTS% %EXCLUDES% /UNILOG+:"%DETAIL%" /TEE
set "RC=%ERRORLEVEL%"

call :log "Robocopy finished with code %RC% (file-by-file detail: %DETAIL%)"
call :decode %RC% 0
if %RC% GEQ 8 (
    call :log "RESULT: FAILED. See the detail log."
    exit /b %RC%
)

if "%DRYRUN%"=="1" goto :done

rem Verification: a second listing-only pass. Exit code 0 means nothing differs.
robocopy "%LIBRARY%" "%DEST%" /E /L /FFT /XJ /NJH /NJS /NP /NDL /NFL %EXCLUDES% >nul
if errorlevel 1 (
    call :log "VERIFY: FAILED. The backup differs from the library."
    exit /b 3
)
call :log "VERIFY: passed. The backup matches the library."

:done
if "%DRYRUN%"=="1" (call :log "RESULT: OK - DRY RUN, nothing was copied.") else (call :log "RESULT: OK")
call :log "Reminder: unplug drive B and store it away from the PC."
call :log "=== MONTHLY FULL BACKUP END ==="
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
if %B2%==2 call :log "  - Extra files in the target that are not in the library were left untouched."
if %B4%==4 call :log "  - Mismatched files or folders were detected."
if %B8%==8 call :log "  - Some files FAILED to copy."
exit /b 0
