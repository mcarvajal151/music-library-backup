@echo off
rem Removes the two scheduled backups (does not touch any files or backups).
schtasks /Delete /TN "MusicLibrary Weekly Backup" /F
schtasks /Delete /TN "MusicLibrary Monthly Backup" /F
pause
