#!/usr/bin/env sh
# Builds the release APK with the live backend URL from env/prod.json.
# Usage (from anywhere):  sh tool/build_apk.sh [--install]
set -e
cd "$(dirname "$0")/.."

ENV_FILE=env/prod.json
if [ ! -f "$ENV_FILE" ]; then
  echo "Missing $ENV_FILE. Copy env/prod.example.json to $ENV_FILE and set API_BASE_URL." >&2
  exit 1
fi
if ! grep -q '"API_BASE_URL": *"https://' "$ENV_FILE"; then
  echo "API_BASE_URL in $ENV_FILE must be an https:// URL." >&2
  exit 1
fi

flutter build apk --release --obfuscate --split-debug-info=build/symbols --dart-define-from-file="$ENV_FILE"

APK=build/app/outputs/flutter-apk/app-release.apk
echo "APK ready: $APK ($(du -h "$APK" | cut -f1))"
if [ "$1" = "--install" ]; then adb install -r "$APK"; fi
