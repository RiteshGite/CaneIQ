# Android distribution

Share the [latest APK](https://github.com/RiteshGite/CaneIQ/releases/latest/download/CaneIQ.apk) and [farmer guide](../farmer.md) together. Keep `farmer.md` at the repository root on `main`. The About screen opens that public page.

## Check before sharing

- Install over the previous signed version. Check the version under **Home → ⓘ** and open **Farmer guide (English)**. Confirm that saved fields remain available.
- Verify weather and irrigation for the named field. Switch fields, check Forecast and return to a saved satellite observation. Follow the [Google setup steps](../farmer.md#7-set-up-google-earth-engine) with an approved account. While OAuth is in testing, adding a project member and adding an app test user are separate steps.
- With chat ready, verify five general questions without fields and up to nine with readings. Check a tap sends one question, the waiting text disappears when the answer starts, and **Clear chat** brings suggestions back.
- Test a gallery scan in airplane mode. Reconnect before refreshing weather or satellite data. Use a disposable test field to check deletion and cancellation.

## Release architecture

The public release runs the six-class classifier with ONNX Runtime on Android. Weather and forecasts use Open-Meteo directly. Maps and place search use internet data. The app needs no developer laptop, Hugging Face Space, FastAPI deployment, API key or USB connection. Satellite analysis uses Google authorization on Android. Android chat uses LiteRT-LM on arm64 and x86_64. The optional model downloads separately. Verify pause, resume, a streamed response, field switching and removal on a 64-bit device before demonstrations.

Register an Android OAuth client for `in.caneiq.android` with the release certificate SHA-1 reported by apksigner. Configure the Google Auth consent screen, the `https://www.googleapis.com/auth/earthengine.readonly` scope and any test users. See [Android authorization](https://developer.android.com/identity/authorization). The user supplies an Earth Engine project ID. The release calls [projects.value.compute](https://developers.google.com/earth-engine/reference/rest/v1/projects.value/compute) directly. Regenerate the query template offline with `backend/venv/bin/python deploy/earth_expression.py` from the project root. Test sign-in, cancellation, a field query and forgetting the project on a Play services device.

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
