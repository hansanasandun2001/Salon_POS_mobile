# Builds the release APK with the live backend URL from env/prod.json.
# Usage (from the repo root):  powershell -ExecutionPolicy Bypass -File tool/build_apk.ps1
# Optional: -Install  installs the APK on the connected device/emulator after the build.
param([switch]$Install)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

$envFile = 'env/prod.json'
if (-not (Test-Path $envFile)) {
  Write-Error "Missing $envFile. Copy env/prod.example.json to $envFile and set API_BASE_URL."
}
$cfg = Get-Content $envFile -Raw | ConvertFrom-Json
if (-not $cfg.API_BASE_URL -or -not $cfg.API_BASE_URL.StartsWith('https://')) {
  Write-Error "API_BASE_URL in $envFile must be an https:// URL."
}

flutter build apk --release --obfuscate --split-debug-info=build/symbols --dart-define-from-file=$envFile
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$apk = 'build/app/outputs/flutter-apk/app-release.apk'
$size = [math]::Round((Get-Item $apk).Length / 1MB, 1)
Write-Host "APK ready: $apk ($size MB)"
if ($Install) { adb install -r $apk }
