# Builds the release apps with the live backend URL from env/prod.json:
#   build/app/outputs/flutter-apk/app-release.apk            universal APK (all phones)
#   build/app/outputs/flutter-apk/app-arm64-v8a-release.apk  small APK for sharing on WhatsApp
#   build/app/outputs/bundle/release/app-release.aab         Google Play bundle
# All are obfuscated (Dart) and minified (R8). Debug symbols go to build/debug-info and are
# zipped OUTSIDE the repo (default: $HOME\keys\symbols, or $env:SALORA_SYMBOLS_DIR) so crash
# stack traces can be read later with `flutter symbolize`.
# Usage (from the repo root):  powershell -ExecutionPolicy Bypass -File tool/build_apk.ps1 [-Install] [-ApkOnly]
param([switch]$Install, [switch]$ApkOnly)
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

$symbols = 'build/debug-info'
$common = @('--release', '--obfuscate', "--split-debug-info=$symbols", '--tree-shake-icons',
  "--dart-define-from-file=$envFile")

flutter build apk @common
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
if (-not $ApkOnly) {
  # Same versionCode as the universal APK (Flutter adds 2000 for arm64 otherwise,
  # and a phone with that APK would refuse the next universal APK as a downgrade).
  flutter build apk @common --split-per-abi --target-platform android-arm64 --android-project-arg=force-version-code-ignoring-abi=true
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  flutter build appbundle @common
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

# Zip the symbols per version, outside git.
$version = (Select-String -Path pubspec.yaml -Pattern '^version:\s*(\S+)').Matches[0].Groups[1].Value
$outDir = if ($env:SALORA_SYMBOLS_DIR) { $env:SALORA_SYMBOLS_DIR } else { Join-Path $HOME 'keys\symbols' }
New-Item -ItemType Directory -Force $outDir | Out-Null
$zip = Join-Path $outDir ("salora-pos-$version-debug-info.zip" -replace '\+', '_')
Compress-Archive -Path "$symbols/*" -DestinationPath $zip -Force
Write-Host "Symbols: $zip"

function Show-Size($path) {
  if (Test-Path $path) { Write-Host ("{0}  {1} MB" -f $path, [math]::Round((Get-Item $path).Length / 1MB, 1)) }
}
Show-Size 'build/app/outputs/flutter-apk/app-release.apk'
Show-Size 'build/app/outputs/flutter-apk/app-arm64-v8a-release.apk'
Show-Size 'build/app/outputs/bundle/release/app-release.aab'
if ($Install) { adb install -r 'build/app/outputs/flutter-apk/app-release.apk' }
