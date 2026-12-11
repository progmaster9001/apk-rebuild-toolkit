
param(
    [string]$Folder = $env:APK_REBUILD_DROPPED_FOLDER,
    [switch]$Sign
)

$ErrorActionPreference = "Stop"

$root = $PSScriptRoot
$sourceDir = Join-Path $root "Game asset code"
$inputDir = Join-Path $root "input"

if ($Folder) {
    $sourceDir = $Folder
}

if (!(Test-Path -LiteralPath $sourceDir -PathType Container)) {
    throw "Source directory not found: $sourceDir"
}

if ($Folder -and (Test-Path -LiteralPath (Join-Path $sourceDir "apktool.yml") -PathType Leaf)) {
    $projects = @(Get-Item -LiteralPath $sourceDir)
} else {
    $projects = @(Get-ChildItem -LiteralPath $sourceDir -Directory |
        Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName "apktool.yml") -PathType Leaf })
}

if ($projects.Count -eq 0) {
    Write-Host "No decoded APK projects found." -ForegroundColor Yellow
    exit 1
}

New-Item -ItemType Directory -Force -Path $inputDir | Out-Null
$failed = 0
$builtApks = [System.Collections.Generic.List[string]]::new()

foreach ($project in $projects) {

    $name = $project.Name
    $outputApk = Join-Path $inputDir "$name.apk"
    $tempApk = Join-Path $inputDir "$name-building.tmp"

    Write-Host "`nBuilding: $name" -ForegroundColor Cyan

    try {
        & apktool b $project.FullName -o $tempApk

        if ($LASTEXITCODE -ne 0) {
            throw "Apktool build failed."
        }

        Move-Item -LiteralPath $tempApk -Destination $outputApk -Force
        $builtApks.Add($outputApk)

        Write-Host "SUCCESS: $outputApk" -ForegroundColor Green
    }
    catch {
        $failed++
        Write-Host "FAILED: $_" -ForegroundColor Red
    }
    finally {
        Remove-Item -LiteralPath $tempApk -ErrorAction SilentlyContinue
    }
}

if ($failed -gt 0) {
    exit 1
}

Write-Host "`nAll builds completed." -ForegroundColor Green
if ($Sign) {
    if ($Folder) {
        & (Join-Path $root "sign-apks.ps1") -ApkPaths ($builtApks.ToArray())
    } else {
        & (Join-Path $root "sign-apks.ps1")
    }
    exit $LASTEXITCODE
}
exit 0
