
$ErrorActionPreference = "Stop"

$root = $PSScriptRoot
$sourceDir = Join-Path $root "Game asset code"
$inputDir = Join-Path $root "input"

New-Item -ItemType Directory -Force -Path $inputDir | Out-Null

if (!(Test-Path $sourceDir)) {
    throw "Source directory not found: $sourceDir"
}

$projects = @(Get-ChildItem $sourceDir -Directory |
    Where-Object {
        Test-Path (Join-Path $_.FullName "apktool.yml")
    })

if ($projects.Count -eq 0) {
    Write-Host "No decoded APK projects found." -ForegroundColor Yellow
    exit 1
}

$failed = 0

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

        Move-Item $tempApk $outputApk -Force

        Write-Host "SUCCESS: $outputApk" -ForegroundColor Green
    }
    catch {
        $failed++
        Write-Host "FAILED: $_" -ForegroundColor Red
    }
    finally {
        Remove-Item $tempApk -ErrorAction SilentlyContinue
    }
}

if ($failed -gt 0) {
    exit 1
}

Write-Host "`nAll builds completed." -ForegroundColor Green
exit 0
