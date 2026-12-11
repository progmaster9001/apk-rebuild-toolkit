
param([string]$Folder = $env:APK_REBUILD_DROPPED_FOLDER)

$ErrorActionPreference = "Stop"

$root = $PSScriptRoot
$originalDir = Join-Path $root "original"
$decodedDir = Join-Path $root "Game asset code"

if ($Folder) {
    if (!(Test-Path -LiteralPath $Folder -PathType Container)) {
        throw "Drop a folder containing APK files onto decode.bat: $Folder"
    }
    $originalDir = $Folder
} else {
    New-Item -ItemType Directory -Force -Path $originalDir | Out-Null
}
New-Item -ItemType Directory -Force -Path $decodedDir | Out-Null

$apks = @(Get-ChildItem -LiteralPath $originalDir -Filter "*.apk" -File)

if ($apks.Count -eq 0) {
    Write-Host "No APKs found in: $originalDir" -ForegroundColor Yellow
    exit 0
}

$success = 0
$skipped = 0
$failed = 0

foreach ($apk in $apks) {

    $destination = Join-Path $decodedDir $apk.BaseName
    $tempDir = "$destination-decoding.tmp"

    Write-Host "`nProcessing: $($apk.Name)" -ForegroundColor Cyan

    if (Test-Path -LiteralPath $destination) {
        Write-Host "SKIPPED: Project already exists." -ForegroundColor Yellow
        $skipped++
        continue
    }

    try {
        if (Test-Path -LiteralPath $tempDir) {
            throw "Temporary directory already exists: $tempDir"
        }

        & apktool d -s $apk.FullName -o $tempDir

        if ($LASTEXITCODE -ne 0) {
            throw "Apktool decoding failed."
        }

        if (!(Test-Path -LiteralPath (Join-Path $tempDir "apktool.yml") -PathType Leaf)) {
            throw "Invalid decoded project."
        }

        Move-Item -LiteralPath $tempDir -Destination $destination

        Write-Host "SUCCESS: $destination" -ForegroundColor Green
        $success++
    }
    catch {
        Write-Host "FAILED: $_" -ForegroundColor Red
        $failed++
    }
}

Write-Host "`n========================================"
Write-Host "DECODING SUMMARY"
Write-Host "========================================"
Write-Host "Successful: $success" -ForegroundColor Green
Write-Host "Skipped:    $skipped" -ForegroundColor Yellow
Write-Host "Failed:     $failed" -ForegroundColor Red

if ($failed -gt 0) {
    exit 1
}

exit 0
