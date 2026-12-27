<#
.SYNOPSIS
    Batch-exports all 9 printable Pool Ball Server parts from "Whole Model 40mm.scad" via OpenSCAD CLI.

.EXAMPLE
    .\export_parts.ps1
    Exports all 9 parts as individual .stl files into .\exports\

.EXAMPLE
    .\export_parts.ps1 -Format 3mf
    Exports all 9 parts as individual .3mf files into .\exports\

.EXAMPLE
    .\export_parts.ps1 -Parts 1,2,3
    Exports only the 3 switchback track pieces.
#>
param(
    [ValidateSet("stl", "3mf")]
    [string]$Format = "stl",

    [string]$OutputDir = (Join-Path $PSScriptRoot "exports"),

    [int[]]$Parts = @(1, 2, 3, 4, 5, 6, 7, 8, 9, 12, 13, 15, 16, 17)
)

$ErrorActionPreference = "Stop"

$scadFile = Join-Path $PSScriptRoot "Whole Model 40mm.scad"
if (-not (Test-Path $scadFile)) {
    throw "Could not find OpenSCAD source file: $scadFile"
}

# Locate OpenSCAD CLI (openscad.com is synchronous on Windows)
$openscadCandidates = @(
    "C:\Program Files\OpenSCAD\openscad.com",
    "C:\Program Files\OpenSCAD (Nightly)\openscad.com",
    "C:\Program Files\OpenSCAD\openscad.exe",
    "C:\Program Files\OpenSCAD (Nightly)\openscad.exe"
)
$openscad = $openscadCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $openscad) {
    $cmd = Get-Command openscad.com, openscad -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { $openscad = $cmd.Source }
}
if (-not $openscad) {
    throw "OpenSCAD not found. Install OpenSCAD or add it to PATH."
}

$partMap = @{
    1  = "01_Upper_Straight_Track"
    2  = "02_Helical_UTurn_Section"
    3  = "03_Lower_Straight_Track"
    4  = "04_50mm_Straight_Level_Track"
    5  = "05_80mm_Straight_OffRamp"
    6  = "06_80mm_Curved_OffRamp_23deg_Left"
    7  = "07_80mm_Curved_OffRamp_23deg_Right"
    8  = "08_80mm_Curved_OffRamp_45deg_Left"
    9  = "09_80mm_Curved_OffRamp_45deg_Right"
    11 = "11_All_Parts_Separated_Layout"
    12 = "12_AdjSlope_OffRamp_Frame"
    13 = "13_AdjSlope_Deck_And_Wedge"
    15 = "15_RubberBand_Brake_OffRamp"
    16 = "16_SJog_CatchTrickle_OffRamp_Body"
    17 = "17_SJog_Bumper_Inserts_Pair"
}

if (-not (Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir | Out-Null
}

Write-Host "Using OpenSCAD: $openscad" -ForegroundColor Cyan
Write-Host "Exporting $($Parts.Count) part(s) as .$Format to $OutputDir`n" -ForegroundColor Cyan

$totalSw = [System.Diagnostics.Stopwatch]::StartNew()
foreach ($partId in $Parts) {
    if (-not $partMap.ContainsKey($partId)) {
        Write-Warning "Skipping unknown render_part value: $partId"
        continue
    }
    $outFile = Join-Path $OutputDir "$($partMap[$partId]).$Format"
    Write-Host ("[{0}] Rendering render_part={1} -> {2} ..." -f (Get-Date -Format "HH:mm:ss"), $partId, (Split-Path $outFile -Leaf)) -NoNewline

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    & $openscad -D "render_part=$partId" -o $outFile $scadFile
    $sw.Stop()

    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $outFile)) {
        Write-Host " FAILED" -ForegroundColor Red
        throw "OpenSCAD failed exporting render_part=$partId (exit code $LASTEXITCODE)."
    }

    $sizeKB = [Math]::Round((Get-Item $outFile).Length / 1KB, 1)
    Write-Host (" OK ({0} KB, {1:N1}s)" -f $sizeKB, $sw.Elapsed.TotalSeconds) -ForegroundColor Green
}

$totalSw.Stop()
Write-Host ("`nAll done in {0:N1}s! Files saved in: {1}" -f $totalSw.Elapsed.TotalSeconds, $OutputDir) -ForegroundColor Cyan
