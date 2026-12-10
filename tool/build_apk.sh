#!/usr/bin/env sh
# Builds the release apps with the live backend URL from env/prod.json:
#   build/app/outputs/flutter-apk/app-release.apk            universal APK (all phones)
#   build/app/outputs/flutter-apk/app-arm64-v8a-release.apk  small APK for sharing on WhatsApp
#   build/app/outputs/bundle/release/app-release.aab         Google Play bundle
# Obfuscated (Dart) + minified (R8). Debug symbols: build/debug-info, zipped OUTSIDE the repo
# (default: $HOME/keys/symbols, or $SALORA_SYMBOLS_DIR).
# Usage (from anywhere):  sh tool/build_apk.sh [--install] [--apk-only]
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

SYMBOLS=build/debug-info
COMMON="--release --obfuscate --split-debug-info=$SYMBOLS --tree-shake-icons --dart-define-from-file=$ENV_FILE"

# shellcheck disable=SC2086
flutter build apk $COMMON
case " $* " in
  *" --apk-only "*) ;;
  *)
    # Same versionCode as the universal APK (no +2000 for arm64).
    # shellcheck disable=SC2086
    flutter build apk $COMMON --split-per-abi --target-platform android-arm64 --android-project-arg=force-version-code-ignoring-abi=true
    # shellcheck disable=SC2086
    flutter build appbundle $COMMON
    ;;
esac

VERSION=$(sed -n 's/^version:[[:space:]]*\([^[:space:]]*\).*/\1/p' pubspec.yaml | tr '+' '_')
OUT_DIR=${SALORA_SYMBOLS_DIR:-$HOME/keys/symbols}
mkdir -p "$OUT_DIR"
ZIP="$OUT_DIR/salora-pos-$VERSION-debug-info.zip"
(cd "$SYMBOLS" && zip -qr - .) > "$ZIP"
echo "Symbols: $ZIP"

# Crash reports (1.2.0): Dart symbols to Crashlytics (needs google-services.json
# + the Firebase CLI). The R8 mapping file is uploaded by the Gradle plugin.
GS=android/app/google-services.json
if [ -f "$GS" ] && command -v firebase >/dev/null 2>&1; then
  APP_ID=$(grep -o '"mobilesdk_app_id": *"[^"]*"' "$GS" | head -1 | sed 's/.*"\([^"]*\)"$/\1/')
  [ -n "$APP_ID" ] && firebase crashlytics:symbols:upload --app="$APP_ID" "$SYMBOLS"
elif [ -f "$GS" ]; then
  echo "Firebase CLI not found: Dart symbols NOT uploaded to Crashlytics (docs/FIREBASE_SETUP.md)."
fi

for f in build/app/outputs/flutter-apk/app-release.apk \
         build/app/outputs/flutter-apk/app-arm64-v8a-release.apk \
         build/app/outputs/bundle/release/app-release.aab; do
  [ -f "$f" ] && echo "$f  $(du -h "$f" | cut -f1)"
done
case " $* " in *" --install "*) adb install -r build/app/outputs/flutter-apk/app-release.apk ;; esac
