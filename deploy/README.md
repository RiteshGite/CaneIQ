# Android distribution

The public release runs the six-class classifier with ONNX Runtime on Android. Weather and forecasts use Open-Meteo directly. Maps and place search use internet data. The app needs no developer laptop, Hugging Face Space, FastAPI deployment, API key or USB connection. Satellite stress analysis and Gemini chat stay in the separate development setup.

## How to build

1. Install the [Android development tools](../README.md#quick-start) including Android Build Tools 36.0.0. Set `JAVA_HOME` to your JDK 17 installation.
2. Configure `~/.config/caneiq/key.properties` with `storeFile` (absolute path), `storePassword`, `keyAlias` and `keyPassword`. Keep this file and the keystore private and backed up. Updates must use the same signing key, package name and a higher build number in `frontend/pubspec.yaml`.
3. From the repository root, run `./deploy/build-release.sh`. The script runs Flutter tests, builds the APK and checks signing, package identity, bundled model assets and native libraries. Outputs are `frontend/build/distribution/CaneIQ.apk` and `CaneIQ.apk.sha256`.
4. Install the release and check GPS, weather, map search and a gallery scan without any ADB port forwarding. The release uses `in.caneiq.android`. The debug app and its fields live under `com.example.sugar_ai`.

## Updating the classifier

The ready-to-use ONNX model and class labels are included in `frontend/android/app/src/release/assets/`. Regenerate them only when changing the backend’s six-class weights. Use a development environment with [backend dependencies](../backend/README.md), `onnx` and `onnxruntime` installed.

```bash
backend/venv/bin/python -m pip install onnx onnxruntime
backend/venv/bin/python deploy/export_model.py
```

The export includes Softmax and checks PyTorch and ONNX probabilities on each sample in `ml/external_images/`. This checks conversion consistency. It does not measure prediction accuracy. Android uses its own bitmap decoding, resizing and quality checks, so near-threshold results can differ. The eleven-class ML notebook checkpoint uses a different architecture.

## Publish an update

Create a GitHub Release for the tested commit. Attach `CaneIQ.apk` and `CaneIQ.apk.sha256` and mark the release as latest. Keep the APK filename unchanged so the [QR code](CaneIQ-QR.png) continues to work. Confirm the downloaded file has the same SHA-256 checksum before sharing. Never add the keystore, passwords, service-account JSON or API tokens to the release.
