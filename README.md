<p align="center"><img src="frontend/assets/images/app_logo.png" width="100" alt="CaneIQ logo"></p>

# CaneIQ · Sugarcane field monitoring

CaneIQ helps growers map sugarcane fields, check weather, screen leaf photos and ask questions about their crop. The Android release runs leaf detection on the phone, including offline. Weather, maps and village search need internet access.

**[Farmer guide in simple English](farmer.md)** · [Save a field](farmer.md#2-save-your-first-field) · [Ask AI](farmer.md#6-ask-ai) · [Register and sign in to Earth Engine](farmer.md#7-set-up-google-earth-engine)

## Install on Android

**[Download CaneIQ.apk](https://github.com/RiteshGite/CaneIQ/releases/latest/download/CaneIQ.apk)** · [Release notes and checksum](https://github.com/RiteshGite/CaneIQ/releases/latest)

<img src="deploy/CaneIQ-QR.png" width="166" alt="Scan to download the latest Android APK">

Open the APK on your Android phone and follow Android’s installation prompts. Only install an APK you trust. You can verify its SHA-256 against the release checksum. Update with the same app installed to retain locally saved fields.

On your phone, tap **Home → ⓘ → Farmer guide (English)** to open the instructions online. The About screen also shows your installed version. Start with **My Fields → Add New Field**. Google sign-in is only needed for satellite analysis.

The standalone version includes English, Marathi and Hindi UI, mapping, per-field irrigation estimates, current weather, four-day forecasts and on-device scanning. Earth Engine analysis and local Qwen chat are optional. The development setup below also supports an optional local Python API.

[Android app](frontend/README.md) · [API and credentials](backend/README.md) · [ML training](ml/README.md) · [Publishing](deploy/README.md) · [Troubleshooting](#troubleshooting)

## What happens when you use the app

| Screen | How it works |
| --- | --- |
| Home | Choose a field in Farm Overview. The weather card names the selected field and uses its center. With no saved fields, weather uses device location. |
| Irrigation Status | Shows Open-Meteo modeled soil moisture at 7–28 cm for each saved field center. Tap refresh for updated readings. Nearby fields can share a weather grid cell. |
| My Fields | Open a field to select it. Deleting a field removes its local boundary and satellite result. Deleting the active field selects the newest remaining field or returns to device location. |
| Field Mapping | Find a village or paste latitude and longitude, choose satellite or street view, mark at least three corners and save a named boundary. |
| Insights | Shows the field boundary and weather. Tap Set up Earth Engine to enable a field-wide vegetation index (NDVI) on Android. |
| Forecast | Shows four days of forecast data and weather-based risk alerts. These alerts are screening rules, not confirmed diagnoses. |
| Image Help | Screens photos on Android using six-class EfficientNet-B1. Debug builds use the local API. Uncertain predictions offer a retry and general preventive guidance. |
| Ask AI | Tap a suggested question or type your own. The phone uses the selected field, available readings and recent chat to answer. |

The irrigation card uses screening thresholds for volumetric water content. Critical means below 20%, Monitor means 20–30%, and Adequate means above 30%. Unavailable means no valid estimate. These estimates do not measure actual irrigation or account for soil type. Check the soil before watering.

## Ask AI on Android

Five starter questions cover soil checks, yellow leaves, pests, heavy rain and mulch. Up to four more appear when readings support them. These cover soil moisture, a comparison between fields, the hottest forecast day and the last NDVI reading. Tap a question to send it. **Preparing your answer…** appears until the first words arrive. Use **⋮ → Clear chat** to show suggestions again.

1. Open **Ask AI** on a supported 64-bit Android device. Allow about 800 MB free for the model and its working cache. Tap **Download** on Wi-Fi and keep this screen open. The app downloads a pinned [Qwen3-0.6B model](https://huggingface.co/litert-community/Qwen3-0.6B/tree/8d42ab5f1db14cad987fac57aeb17d070f9e180d) (Apache 2.0, 343 MB) from Hugging Face and verifies its SHA-256. You can pause and resume, or remove the model from the chat menu.
2. Select a field and expand **Field readings**. CaneIQ gathers current weather, modeled soil moisture at two depths, irrigation status and any saved NDVI with its observation date. The four-day forecast applies to the selected field. Other field summaries fit within a limited prompt, so select a specific field for detail. Leaf photos and scan results are separate from chat.
3. Ask a question. [LiteRT-LM](https://github.com/google-ai-edge/LiteRT-LM) generates text on the phone without an account or API key. The prompt includes the most recent two exchanges in shortened form. Switching fields or leaving the screen clears this conversation. The app requests the selected language. Accuracy, translation and speed vary.
4. Chat works offline after setup. Online weather uses the same field centers and 30-minute cache as Home. Refresh to reload readings. Missing observations stay unavailable. Never rely solely on generated advice for irrigation or chemical treatment. Compare the answer with the displayed readings and ask a local agronomist.

## Satellite insights on Android

The [step-by-step registration and sign-in guide](farmer.md#7-set-up-google-earth-engine) covers new projects, shared projects, Google permissions and test accounts. Registration requirements vary by use. Check [Google’s eligibility and billing guidance](https://developers.google.com/earth-engine/guides/access) before choosing a plan.

1. Save a field, then open **Insights**. When you have several fields, tap the selected field on Home or Insights to switch. The selection applies to Home, Insights and Forecast and survives an app restart. Saving a new field selects it.
2. In **Satellite insights → Set up Earth Engine**, enter the ID of a [registered Earth Engine project](https://developers.google.com/earth-engine/guides/access) with the API enabled. Use an account that can compute values and use services on that project.
3. Tap **Save → Analyze with Google**. Choose the authorized account and grant read-only access. A test-mode OAuth app requires an approved test account. Google Play services and internet access are required.
4. Review the observation date and mean NDVI. The app selects the latest Sentinel-2 surface reflectance scene within 90 UTC days with less than 20% scene cloud cover. It averages valid vegetation, bare ground and water pixels inside the field at 10 m. The overlay shows one field average. Below 0.4 flags a field for inspection. Bare soil, harvesting and water can also lower the index. If the chosen scene has no valid pixels, try again later.

Starting with v1.3.0, the phone saves the project ID and the last successful NDVI summary and observation date for each field. Returning to Insights restores that result locally. Use **Refresh analysis** for a new query, or tap the account icon to choose another Google account. A failed refresh leaves the previous observation visible. Analysis sends the selected boundary to Google Earth Engine and consumes project quota. Changing or forgetting the project clears the saved summaries. CaneIQ does not persist Google access tokens. To revoke consent, remove the app in [Google Account connections](https://myaccount.google.com/connections).

## How the components fit together

```mermaid
flowchart LR
    A[Flutter app] <-->|Field boundaries| H[(Hive on device)]
    A -->|Android release| K[On-device ONNX model]
    A -->|Development via ADB| B[FastAPI on port 8000]
    A --> C[Map tiles, place search and weather]
    B --> D[Open-Meteo]
    B --> E[Google Earth Engine]
    A -->|Optional Android OAuth| E
    A -->|Private Android chat| F[Qwen3 via LiteRT-LM]
    B --> G[Six-class PyTorch model]
    I[ML notebooks] --> J[Separate eleven-class checkpoint]
```

| Directory | Contents |
| --- | --- |
| [frontend/](frontend/) | Flutter screens, local storage, translations, Android build and tests |
| [backend/](backend/) | FastAPI routes, weather and satellite services, leaf inference and the app checkpoint |
| [ml/](ml/) | Dataset preparation, exploratory analysis, training, evaluation and sample images |
| [deploy/](deploy/) | Signing, model export, APK verification and release instructions |

**Model compatibility.** The app works with the included six-class checkpoint. The imported research pipeline trains an eleven-class model with different preprocessing and a different classifier. Both files have the same name. Keep them in their respective folders. [Read the handoff notes](ml/README.md#model-compatibility) before switching models.

## Quick start

These steps are for developers. For phone installation use the APK above.

Tested on Fedora with Flutter 3.41.2, Dart 3.11, Python 3.12, JDK 17 and the Android SDK. Install Android Studio, Flutter and Android SDK Platform 36 with Platform Tools. Use `flutter doctor -v` to check the Android toolchain. The first build may download the NDK, CMake and additional SDK components.

### 1. Prepare the project once

```bash
git clone https://github.com/RiteshGite/CaneIQ.git
cd CaneIQ
python3.12 -m venv backend/venv
backend/venv/bin/python -m pip install --upgrade pip
backend/venv/bin/python -m pip install -r backend/requirements.txt
cp -n backend/.env.example backend/.env
(cd frontend && flutter pub get)
flutter doctor -v
```

On a CPU-only laptop, see the [smaller PyTorch installation](backend/README.md#installation) before installing requirements. No training is needed. Weather, mapping and leaf inference can run without cloud keys. See the [backend configuration](backend/README.md#configuration) for local satellite analysis. Android chat runs independently.

### 2A. Run on an Android emulator

In Android Studio’s Device Manager, create an **x86_64** virtual phone. The Linux launcher uses `Pixel_8a` by default. Run these commands from the repository root.

```bash
./run-android.sh
```

The launcher builds a debug APK, starts or reuses one emulator, starts or reuses the API, forwards port 8000 and opens CaneIQ. Keep the terminal open. Use `./run-android.sh --skip-build` to reuse the last APK if the app code has not changed. Use `CANEIQ_AVD=My_AVD ./run-android.sh` to start a differently named x86_64 AVD when none is running.

The launcher sets the Pixel_8a simulated location to Matoshri College, Eklahare, Nashik. For your farm, search the map or change **Extended controls → Location**. Saving a boundary changes the weather source.

### 2B. Run on an Android phone

Enable developer options and USB debugging, connect with a data cable and accept the phone’s debugging prompt. Use two terminals from the repository root. Skip the first if the backend is already running.

**Terminal 1 · API**

```bash
cd backend
venv/bin/python -m uvicorn main:app --host 127.0.0.1 --port 8000
```

**Terminal 2 · phone**

```bash
adb devices
adb -d reverse tcp:8000 tcp:8000
cd frontend
flutter devices
flutter run -d PHONE_SERIAL
```

Replace `PHONE_SERIAL` with the phone ID from `adb devices`. Flutter builds for the phone’s architecture. Keep USB connected and repeat port forwarding after reconnecting. See the [Android guide](frontend/README.md) for Android Studio and multi-device use.

### 3. Check your first field

1. Open [the API status page](http://127.0.0.1:8000/) on the computer. The response should include `Smart Sugarcane API Online`.
2. Allow location access or use **Add New Field → Search**. Enter a village or a coordinate pair such as `19.990682, 73.910863`.
3. Choose **Draw Boundary**, tap the corners, then **Save Field**. Name the field and save.
4. Open the field or **Insights**. Check the observation date before interpreting the status. In **Image Help**, try a clear leaf photo in even light.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Phone cannot reach the API | Confirm the API is running and check `adb -d reverse --list`. Use `-e` for an emulator. |
| Wrong location or weather | Check the device’s simulated GPS and which field is selected. |
| Insights has no analysis | Save a field first. In the APK, check [Google access](farmer.md#check-access), the project ID and field outline. For a debug build, check the local API logs. |
| Build is slow or the emulator stops | Use one AVD. Close it before the first build on a low-memory laptop, or use a USB phone. |
| Chat unavailable | Use a 64-bit Android device and check available storage. Resume a partial download or remove the model and download it again. |
| Stale dependencies | Run `flutter pub get` from `frontend/` and rebuild without `--skip-build`. |

## Data and limitations

Boundaries are stored on the device. Uninstalling the app or clearing its data may remove them. The release processes leaf images locally. Weather coordinates and place searches are sent to [Open-Meteo](https://open-meteo.com/) and map tiles are fetched from imagery providers. The free weather service is for non-commercial use. In development, photos go to your local PyTorch API and optional satellite analysis uses external services. The training dataset and private credentials are excluded from Git. The local debug setup is intended for development. Validate field conditions before acting on model predictions.
