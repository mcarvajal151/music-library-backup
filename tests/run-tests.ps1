# Test suite for music-library-backup. Uses throwaway folders only.
$ErrorActionPreference = 'Stop'
$root    = Split-Path $PSScriptRoot -Parent
$work    = Join-Path ([IO.Path]::GetTempPath()) ("mlb-test-" + [guid]::NewGuid().ToString('N'))
$lib     = Join-Path $work 'library'
$a       = Join-Path $work 'driveA'
$b       = Join-Path $work 'driveB'
$scripts = Join-Path $work 'scripts'
New-Item -ItemType Directory -Force -Path $lib, $a, $b | Out-Null
Copy-Item (Join-Path $root 'src') $scripts -Recurse
$accent = 'Caf' + [char]0xE9 + ' song.mp3'

$script:fail = 0
function Check($name, $ok) {
    if ($ok) { Write-Host "PASS  $name" } else { Write-Host "FAIL  $name"; $script:fail++ }
}
function Set-Config($dry, $mirror, $libPath = $lib) {
    $lines = @(
        '@echo off',
        "set `"LIBRARY=$libPath`"",
        "set `"DRIVE_A=$a`"",
        "set `"DRIVE_B=$b`"",
        "set `"DRYRUN=$dry`"",
        "set `"MIRROR=$mirror`"",
        'set "LOGDIR=%~dp0logs"'
    )
    Set-Content -Path (Join-Path $scripts 'config.bat') -Value $lines -Encoding ASCII
}
function Run-Bat($name) {
    & cmd.exe /c "`"$(Join-Path $scripts $name)`"" | Out-Null
    return $LASTEXITCODE
}

# Sample library
New-Item -ItemType Directory -Force -Path (Join-Path $lib 'House\Deep') | Out-Null
Set-Content (Join-Path $lib 'House\Deep\track1.mp3') 'aaa'
Set-Content (Join-Path $lib $accent) 'bbb'
Set-Content (Join-Path $lib '.DS_Store') 'junk'
Set-Content (Join-Path $lib 'Thumbs.db') 'junk'
Set-Content (Join-Path $lib 'dup1.wav') 'same content'
Set-Content (Join-Path $lib 'dup2.wav') 'same content'

# 1. Dry run copies nothing
Set-Config 1 0
$rc = Run-Bat 'backup_weekly.bat'
Check 'weekly dry run exits 0' ($rc -eq 0)
Check 'weekly dry run copies nothing' (-not (Test-Path (Join-Path $a 'Current\House')))

# 2. Real weekly backup
Set-Config 0 0
$rc = Run-Bat 'backup_weekly.bat'
Check 'weekly real run exits 0' ($rc -eq 0)
Check 'nested file copied' (Test-Path (Join-Path $a 'Current\House\Deep\track1.mp3'))
Check 'accented filename copied' (Test-Path (Join-Path $a "Current\$accent"))
Check '.DS_Store excluded' (-not (Test-Path (Join-Path $a 'Current\.DS_Store')))
Check 'Thumbs.db excluded' (-not (Test-Path (Join-Path $a 'Current\Thumbs.db')))

# 3. Incremental: new file picked up
Set-Content (Join-Path $lib 'new.mp3') 'ccc'
Run-Bat 'backup_weekly.bat' | Out-Null
Check 'new file picked up on next run' (Test-Path (Join-Path $a 'Current\new.mp3'))

# 4. MIRROR=0 keeps deleted files, MIRROR=1 removes them
Remove-Item (Join-Path $lib 'new.mp3')
Run-Bat 'backup_weekly.bat' | Out-Null
Check 'MIRROR=0 keeps deleted file' (Test-Path (Join-Path $a 'Current\new.mp3'))
Set-Config 0 1
Run-Bat 'backup_weekly.bat' | Out-Null
Check 'MIRROR=1 removes deleted file' (-not (Test-Path (Join-Path $a 'Current\new.mp3')))

# 5. Monthly full backup + verification
Set-Config 0 0
$rc = Run-Bat 'backup_monthly.bat'
Check 'monthly exits 0' ($rc -eq 0)
Check 'monthly creates dated folder' (@(Get-ChildItem $b -Directory -Filter 'Full_*').Count -eq 1)
$mlog = Get-ChildItem (Join-Path $scripts 'logs') -Filter 'monthly_*.log' | Where-Object { $_.Name -notlike '*robocopy*' } | Select-Object -First 1
Check 'monthly verification passed' ((Get-Content $mlog.FullName -Raw) -match 'VERIFY: passed')

# 6. Missing library is reported
Set-Config 0 0 (Join-Path $work 'does-not-exist')
$rc = Run-Bat 'backup_weekly.bat'
Check 'missing library exits 1' ($rc -eq 1)

# 7. Duplicate finder
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $scripts 'find_duplicates.ps1') -Library $lib | Out-Null
Check 'duplicate report written' (@(Get-ChildItem (Join-Path $scripts 'logs') -Filter 'duplicates_*.csv' -ErrorAction SilentlyContinue).Count -ge 1)
Check 'duplicates never deleted' ((Test-Path (Join-Path $lib 'dup1.wav')) -and (Test-Path (Join-Path $lib 'dup2.wav')))

Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
if ($script:fail -gt 0) { Write-Host "$($script:fail) check(s) failed"; exit 1 }
Write-Host 'All checks passed'
