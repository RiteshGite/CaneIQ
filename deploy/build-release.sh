#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../frontend"
test -r "$HOME/.config/caneiq/key.properties" || { echo "Missing signing credentials" >&2; exit 1; }
test -s android/app/src/release/assets/leaf.onnx || { echo "Export the model first" >&2; exit 1; }
sdk=${ANDROID_HOME:-$HOME/Android/Sdk}
tools="$sdk/build-tools/36.0.0"
export GRADLE_OPTS="${GRADLE_OPTS:-} -Dorg.gradle.daemon=false -Dorg.gradle.workers.max=1"
flutter pub get
flutter test --no-pub
flutter build apk --release --no-pub
apk=build/app/outputs/flutter-apk/app-release.apk
"$tools/apksigner" verify --print-certs "$apk"
"$tools/aapt" dump badging "$apk" > build/package-info.txt
grep "^package: name='in.caneiq.android'" build/package-info.txt
python3 - "$apk" <<'PY'
import sys
from zipfile import ZipFile
from pathlib import Path
with ZipFile(sys.argv[1]) as apk:
    for name in ['assets/leaf.onnx', 'assets/leaf-labels.txt']:
        if apk.read(name) != (Path('android/app/src/release') / name).read_bytes():
            raise SystemExit('Missing or mismatched model assets')
    for abi in ['arm64-v8a', 'armeabi-v7a', 'x86_64']:
        for lib in ['libapp.so','libonnxruntime.so','libonnxruntime4j_jni.so']:
            apk.getinfo('lib/' + abi + '/' + lib)
        if abi in ['arm64-v8a', 'x86_64']:
            apk.getinfo('lib/' + abi + '/liblitertlm_jni.so')
PY
mkdir -p build/distribution
cp "$apk" build/distribution/CaneIQ.apk
cd build/distribution
sha256sum CaneIQ.apk > CaneIQ.apk.sha256
