@echo off
rem ============================================================
rem  Creates the two scheduled backups in Windows Task Scheduler.
rem  Run ONCE, from the folder where the scripts will permanently live.
rem  Re-run it after changing the times below (it overwrites the old tasks).
rem  Weekly: every Sunday 22:00 | Monthly: 1st of the month 22:30
rem ============================================================
setlocal

schtasks /Create /TN "MusicLibrary Weekly Backup" /TR "\"%~dp0backup_weekly.bat\"" /SC WEEKLY /D SUN /ST 22:00 /F
schtasks /Create /TN "MusicLibrary Monthly Backup" /TR "\"%~dp0backup_monthly.bat\"" /SC MONTHLY /D 1 /ST 22:30 /F

echo.
echo Done. Check them in Task Scheduler (Start menu, type "Task Scheduler").
echo In each task: Properties, Settings tab, tick "Run task as soon as possible after a
echo scheduled start is missed" so a missed night (PC off) runs when the PC is next on.
pause
