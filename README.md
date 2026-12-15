# music-library-backup

Simple, free, scheduled backups for a large music library on a Windows PC. No installs beyond what Windows already has.

- **Weekly incremental backup** to a drive that stays plugged in (only new or changed files are copied).
- **Monthly full backup** to a separate drive, written to a dated folder and verified afterwards.
- **Duplicate finder** that reports identical files by content (never deletes anything).
- **One settings file** and a one-click installer for Windows Task Scheduler.

Built on Windows' own `robocopy`, so it is fast, restartable and handles large libraries.

> **Safe by default.** The shipped settings run in *dry run* mode (nothing is copied) and never delete anything from your backup. You switch to real backups yourself once the log looks right.

## Quick start

1. Download the latest zip from [Releases](../../releases) (or clone this repo) and move the `src` folder somewhere permanent, e.g. `C:\MusicBackupScripts`.
2. Edit `config.bat`: set `LIBRARY`, `DRIVE_A` and `DRIVE_B`.
3. Double-click `backup_weekly.bat` and read the newest file in `logs\`.
4. Change `DRYRUN=1` to `DRYRUN=0` in `config.bat` and run it again for the real backup.
5. Double-click `install_tasks.bat` to schedule the weekly (Sunday 22:00) and monthly (1st, 22:30) runs.

Full instructions, troubleshooting and what the logs mean: [docs/user-guide.md](docs/user-guide.md).

## What is in `src/`

| File | Purpose |
|---|---|
| `config.bat` | The only file you normally edit |
| `backup_weekly.bat` | Incremental backup to drive A |
| `backup_monthly.bat` | Full dated backup to drive B, with verification |
| `find_duplicates.bat` / `.ps1` | Duplicate report |
| `install_tasks.bat` / `uninstall_tasks.bat` | Add or remove the scheduled tasks |

## Optional: use the same library from a Mac

See [docs/mac-sharing.md](docs/mac-sharing.md) for sharing the library over your home network to a MacBook.

## Project status and roadmap

Early (v0.x). It works for the author's weekly and monthly runs, but it has had limited testing on other machines. See [docs/ROADMAP.md](docs/ROADMAP.md) for where this is going (cross-platform core, simple app) and [CONTRIBUTING.md](CONTRIBUTING.md) to help.

## Disclaimer

Backups are only as good as your last successful restore test. Check your logs, and occasionally open files from the backup drives. Provided as-is under the [MIT license](LICENSE).
