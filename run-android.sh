#!/usr/bin/env bash
# Build before opening the emulator to reduce peak memory use.
set -euo pipefail
cd "$(dirname "$0")"
jdk=${JAVA_HOME:-$(find "$HOME/jdks" -maxdepth 1 -type d -name "jdk-17*" -print -quit 2>/dev/null || true)}
if [[ -x "$jdk/bin/java" ]]; then export JAVA_HOME="$jdk"; fi
sdk=${ANDROID_HOME:-$HOME/Android/Sdk}
adb="$sdk/platform-tools/adb"
if [[ ${1:-} != --skip-build || ! -f frontend/build/app/outputs/flutter-apk/app-debug.apk ]]; then
(cd frontend && GRADLE_OPTS="${GRADLE_OPTS:-} -Dorg.gradle.daemon=false -Dorg.gradle.workers.max=2" flutter build apk --debug --target-platform android-x64)
fi
if ! "$adb" devices | grep -q '^emulator-'; then
  "$sdk/emulator/emulator" -avd "${CANEIQ_AVD:-Pixel_8a}" -memory 2048 -cores 2 -no-snapshot-save &
  emulator_pid=$!
  until "$adb" devices | grep -q '^emulator-'; do
    kill -0 "$emulator_pid" 2>/dev/null || { echo 'Pixel failed to start.' >&2; exit 1; }
    sleep 2
  done
fi
timeout 120 "$adb" -e wait-for-device
device=$("$adb" -e get-serialno)
android() { "$adb" -s "$device" "$@"; }
deadline=$((SECONDS + 240))
until [[ $(android shell getprop sys.boot_completed | tr -d '\r') == 1 ]]; do
  if [[ -n ${emulator_pid:-} ]] && ! kill -0 "$emulator_pid" 2>/dev/null; then echo "Emulator stopped." >&2; exit 1; fi
  (( SECONDS < deadline )) || { echo 'Android boot timed out.' >&2; exit 1; }
  sleep 2
done

api_ready() {
  curl -fs --max-time 2 http://127.0.0.1:8000/ | grep -q 'Smart Sugarcane API Online'
}
if ! api_ready; then
  (cd backend && exec venv/bin/python -m uvicorn main:app --host 127.0.0.1 --port 8000) &
  api_pid=$!
  trap 'kill "$api_pid" 2>/dev/null || true' EXIT
  until api_ready; do
    kill -0 "$api_pid" 2>/dev/null || { echo 'Backend failed to start.' >&2; exit 1; }
    sleep 1
  done
fi
# Matoshri College, Eklahare. Emulator console expects longitude first.
if android emu avd name | tr -d "\r" | grep -x Pixel_8a > /dev/null; then
  android emu geo fix 73.910863 19.990682
fi
android reverse tcp:8000 tcp:8000
android install -r frontend/build/app/outputs/flutter-apk/app-debug.apk
android shell am start -W -n com.example.sugar_ai/.MainActivity
if [[ -n ${api_pid:-} ]]; then
  echo 'Keep this terminal open for the API. Press Ctrl+C to stop it.'
  wait "$api_pid"
fi
if [[ -n ${emulator_pid:-} ]]; then wait "$emulator_pid"; fi
