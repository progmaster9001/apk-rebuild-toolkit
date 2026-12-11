
param([string[]]$ApkPaths)

$ErrorActionPreference = "Stop"

$root = $PSScriptRoot
$inputDir = Join-Path $root "input"
$outputDir = Join-Path $root "output"
$keystore = Join-Path $root "custom.keystore"
$keyAlias = "mhrise"

$buildTools = "C:\Android\build-tools\35.0.0"
$zipalign = Join-Path $buildTools "zipalign.exe"
$apksigner = Join-Path $buildTools "apksigner.bat"

New-Item -ItemType Directory -Force -Path $inputDir, $outputDir | Out-Null

foreach ($file in @($keystore, $zipalign, $apksigner)) {
    if (!(Test-Path $file)) {
        throw "Missing required file: $file"
    }
}

if ($ApkPaths) {
    $apks = @(Get-Item -LiteralPath $ApkPaths)
} else {
    $apks = @(Get-ChildItem -LiteralPath $inputDir -Filter "*.apk" -File)
}

if ($apks.Count -eq 0) {
    Write-Host "No APKs found in input folder." -ForegroundColor Yellow
    exit 0
}

$failed = 0
foreach ($apk in $apks) {

    $name = $apk.BaseName
    $aligned = Join-Path $outputDir "$name-aligned.tmp.apk"
    $signed = Join-Path $outputDir "$name-signed.apk"

    Write-Host "`nProcessing: $($apk.Name)" -ForegroundColor Cyan

    try {
        Write-Host "[1/3] Aligning APK..."

        & $zipalign -P 16 -f 4 $apk.FullName $aligned

        if ($LASTEXITCODE -ne 0) {
            throw "Alignment failed."
        }

        Write-Host "[2/3] Signing APK..."

        & $apksigner sign --ks $keystore --ks-key-alias $keyAlias --out $signed $aligned

        if ($LASTEXITCODE -ne 0) {
            throw "Signing failed."
        }

        Write-Host "[3/3] Verifying APK..."

        & $apksigner verify --verbose $signed

        if ($LASTEXITCODE -ne 0) {
            throw "Signature verification failed."
        }

        & $zipalign -c -P 16 4 $signed

        if ($LASTEXITCODE -ne 0) {
            throw "Alignment verification failed."
        }

        Write-Host "SUCCESS: $signed" -ForegroundColor Green
    }
    catch {
        $failed++
        Write-Host "FAILED: $_" -ForegroundColor Red
        Remove-Item -LiteralPath $signed -ErrorAction SilentlyContinue
    }
    finally {
        Remove-Item -LiteralPath $aligned -ErrorAction SilentlyContinue
    }
}

Write-Host "`nProcessing completed." -ForegroundColor Cyan
if ($failed -gt 0) {
    exit 1
}
exit 0
