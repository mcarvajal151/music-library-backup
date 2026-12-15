# User guide

High level plan: one master library on the Windows PC. Weekly incremental backup to drive A, monthly full backup to a separate drive B.

## What is in this folder

| File | What it does |
|---|---|
| `config.bat` | The only file to edit: library path, drive A/B paths, dry-run and mirror switches |
| `backup_weekly.bat` | Incremental copy, library to drive A (only new/changed files) |
| `backup_monthly.bat` | Full copy, library to a dated folder on drive B, then verifies it |
| `find_duplicates.bat` / `.ps1` | Reports duplicate files by content. Report only, never deletes |
| `install_tasks.bat` | Creates the Sunday and 1st-of-month schedules in Windows Task Scheduler |
| `uninstall_tasks.bat` | Removes those two schedules (leaves all files alone) |
| `logs\` | Created on first run, next to the scripts (see "Where the logs are" below) |

`DRYRUN=1` is the default: the first run only lists what it would copy.

## Part 1: install the backups (about 20 minutes)

1. Open `config.bat` and set `LIBRARY`, `DRIVE_A` and `DRIVE_B` to your real paths. Check drive letters in File Explorer, under This PC.
2. Plug in drive A and double-click `backup_weekly.bat`. With `DRYRUN=1` it only lists files. Open the newest file in `logs\` and confirm it lists what you expect.
3. In `config.bat` change `DRYRUN=1` to `DRYRUN=0`, save, and run `backup_weekly.bat` again. The first run copies everything and takes hours for 200 GB. Later runs take minutes.
4. Plug in drive B and run `backup_monthly.bat` once the same way (it should end with "Verification passed").
5. Double-click `install_tasks.bat` once. It schedules weekly (Sunday 22:00) and monthly (1st, 22:30) runs.
6. Open Task Scheduler, open each new task, go to Properties, Settings, and tick "Run task as soon as possible after a scheduled start is missed".

Monthly routine: plug drive B in before the 1st, unplug it after "Verification passed" appears in the log, and store it away from the PC. Delete old `Full_` folders by hand when drive B fills up (keep the last 2 or 3). A 200 GB library needs a drive of at least 1 TB to hold several months.

`MIRROR=0` means a file you delete from the library stays in the weekly backup, so you can get it back. Set `MIRROR=1` only if you want the backup to match the library exactly.

## Part 2: open and maintain the scripts

These scripts are plain text files, so any editor works. Both Visual Studio and Visual Studio Code can open the whole folder, which is the easiest way to see everything at once.

Visual Studio Code (lighter, free, recommended for scripts):

1. Install from code.visualstudio.com if you don't have it.
2. File, Open Folder, choose `C:\MusicLibrary\src`. All files appear in the Explorer panel on the left.
3. Click `config.bat` to edit paths or switches, then save with Ctrl+S. Nothing else is needed: the scheduled tasks run the saved file next time.
4. To run something on demand: Terminal, New Terminal (Ctrl+`), then type `.\backup_weekly.bat` and press Enter. Output appears right there. (The `.\` is required in the default PowerShell terminal.)
5. Open any file in `logs\` to see what a past run did.

Full Visual Studio (the big IDE): File, Open, Folder, choose the same folder. Files appear in Solution Explorer in Folder View, and you can edit and save them the same way. It has no built-in button for running `.bat` files, so run them by double-clicking in File Explorer or from Tools, Command Line, Developer PowerShell.

Changing the schedule: edit the times in `install_tasks.bat`, save, and double-click it again (it overwrites the old tasks).

Optional history: in VS Code, Source Control, Initialize Repository, then commit after each change. That gives you an undo history for every edit.

### Updating scripts

After any update, set `DRYRUN=1`, run once, check the log, then set it back to `0`.

## Where the logs are

Every run writes to the `logs` folder that sits next to the scripts (for example `C:\MusicLibrary\src\logs`). Two files per run, named with the run date:

- `weekly_YYYY-MM-DD.log` and `monthly_YYYY-MM-DD.log`: what the script did, with timestamps. Start, source and target, settings (DRYRUN, MIRROR), the robocopy result code explained in plain words, the monthly verification result, and the final RESULT line.
- `weekly_YYYY-MM-DD_robocopy.log` and `monthly_YYYY-MM-DD_robocopy.log`: the file-by-file detail from Robocopy (New File, Newer, *EXTRA File) and its totals table. These are Unicode files: open them in VS Code, not Notepad.
- `duplicates_YYYY-MM-DD.csv`: written only when the duplicate scan finds something.

Logs are appended, so running twice on the same day adds to the same file. Old logs are never deleted automatically; delete them by hand now and then.

What happens to files you delete from the library: with `MIRROR=0` (default) the weekly backup keeps them, and the log marks them `*EXTRA File` (kept). With `MIRROR=1` they are removed from the weekly backup on the next real run. Each monthly full backup is a fresh dated folder, so a file deleted from the library is simply missing from the next month's folder but still present in older `Full_` folders.

## Troubleshooting

- "Library folder not found" or "drive not connected": the path or drive letter in `config.bat` is wrong, or the drive is unplugged. Drive letters can change when drives are plugged into different ports.
- Backup ran but the log says DRY RUN: `DRYRUN` is still `1` in `config.bat`.
- Log garbled in Notepad: open it in VS Code (the logs are saved as Unicode so accented track names are correct).
- Mac cannot connect: confirm the PC is awake, both devices are on the same network, and try the IP address instead of the name.
- Task did not run: Task Scheduler, find "MusicLibrary Weekly Backup", check Last Run Result. The PC must be on and you must be signed in at the scheduled time (or tick the missed-start setting from step 6).