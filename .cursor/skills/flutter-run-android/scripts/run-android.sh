#!/usr/bin/env bash
# HelloFlutter: build debug and run on connected Android device.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../../../../" && pwd)"
cd "$ROOT"

export PATH="${FLUTTER_ROOT:-/Users/dygu/fvm/versions/3.41.7}/bin:$PATH"
export ANDROID_HOME="${ANDROID_HOME:-/Users/dygu/Library/Android/sdk}"
export PUB_HOSTED_URL="${PUB_HOSTED_URL:-https://pub.flutter-io.cn}"
export FLUTTER_STORAGE_BASE_URL="${FLUTTER_STORAGE_BASE_URL:-https://storage.flutter-io.cn}"

if ! command -v flutter >/dev/null 2>&1; then
  echo "error: flutter not found. Set FLUTTER_ROOT or install FVM Flutter." >&2
  exit 1
fi

echo "==> Flutter: $(flutter --version 2>&1 | head -1)"
echo "==> Project: $ROOT"
echo "==> pub get"
flutter pub get

echo "==> devices"
flutter devices

DEVICE_ID="${DEVICE_ID:-}"
if [[ -z "$DEVICE_ID" ]]; then
  DEVICE_ID="$(flutter devices --machine 2>/dev/null | python3 -c "
import json, sys
devices = json.load(sys.stdin)
for d in devices:
    if d.get('platformType') == 'android' and not d.get('emulator', False):
        print(d['id'])
        sys.exit(0)
for d in devices:
    if d.get('platformType') == 'android':
        print(d['id'])
        sys.exit(0)
" 2>/dev/null || true)"
fi
if [[ -z "$DEVICE_ID" ]]; then
  DEVICE_ID="$(adb devices 2>/dev/null | awk '/\tdevice$/{print $1; exit}')"
fi

if [[ -z "$DEVICE_ID" ]]; then
  echo "error: no Android device. Connect phone with USB debugging." >&2
  exit 1
fi

MODE="${MODE:-run}"
case "$MODE" in
  install)
    echo "==> flutter build apk --debug"
    flutter build apk --debug
    echo "==> flutter install --debug -d $DEVICE_ID"
    flutter install --debug -d "$DEVICE_ID"
    echo "==> launch MainActivity"
    adb -s "$DEVICE_ID" shell am start -n com.example.hello_flutter/.MainActivity
  ;;
  run|*)
    echo "==> flutter run -d $DEVICE_ID (MODE=install for build+install only)"
    exec flutter run -d "$DEVICE_ID"
    ;;
esac
