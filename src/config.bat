@echo off
rem ============================================================
rem  MUSIC LIBRARY BACKUP - SETTINGS (the only file you normally edit)
rem ============================================================

rem --- 1. Where things live. Change the drive letters to match your PC. ---
rem Master library on this Windows PC:
set "LIBRARY=C:\Music"
rem Backup drive A (stays plugged in) - weekly incremental goes here:
set "DRIVE_A=D:\MusicBackup_Weekly"
rem Backup drive B (separate drive, unplugged after use) - monthly full goes here:
set "DRIVE_B=E:\MusicBackup_Monthly"

rem --- 2. Options ---
rem DRYRUN=1 -> only LISTS what would be copied (nothing is written). Safe for testing.
rem DRYRUN=0 -> real backup. Switch to 0 once the dry run log looks right.
set "DRYRUN=1"

rem MIRROR=0 -> files you delete from the library STAY in the weekly backup (safer).
rem MIRROR=1 -> the weekly backup also removes files you deleted from the library.
set "MIRROR=0"

rem --- 3. Logs are saved next to the scripts (no need to change) ---
set "LOGDIR=%~dp0logs"
