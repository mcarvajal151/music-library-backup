# Finds duplicate files in the music library by CONTENT (SHA-256), not by name.
# REPORT ONLY: this script never deletes or moves anything.
# Run it through find_duplicates.bat (reads the library path from config.bat).

param(
    [Parameter(Mandatory = $true)][string]$Library,
    [string]$OutDir
)

# Default the report folder to "logs" next to this script.
# (Computed here, not in param(), because $PSScriptRoot can be empty inside a param default.)
if (-not $OutDir) {
    $scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
    $OutDir = Join-Path $scriptDir "logs"
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$stamp  = Get-Date -Format "yyyy-MM-dd"
$report = Join-Path $OutDir "duplicates_$stamp.csv"

Write-Host "Scanning $Library (this can take a while for 200 GB)..."

$files = Get-ChildItem -LiteralPath $Library -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -ne ".DS_Store" -and $_.Length -gt 0 }

# Only files with the same size can be identical, so hash just those (much faster).
$candidates = $files | Group-Object Length | Where-Object { $_.Count -gt 1 } | ForEach-Object { $_.Group }

$hashed = foreach ($f in $candidates) {
    [pscustomobject]@{
        Hash   = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash
        SizeMB = [math]::Round($f.Length / 1MB, 2)
        Path   = $f.FullName
    }
}

$groups = $hashed | Group-Object Hash | Where-Object { $_.Count -gt 1 }

if (-not $groups) {
    Write-Host "No duplicates found."
    exit 0
}

$groups | ForEach-Object { $_.Group } | Sort-Object Hash, Path |
    Export-Csv -NoTypeInformation -Encoding UTF8 -Path $report

$wasted = ($groups | ForEach-Object { ($_.Count - 1) * $_.Group[0].SizeMB } | Measure-Object -Sum).Sum
Write-Host ("Found {0} duplicate sets, about {1:N0} MB of wasted space." -f $groups.Count, $wasted)
Write-Host "Report: $report"
Write-Host "Open it in Excel, decide which copy to keep, and delete the others yourself."
