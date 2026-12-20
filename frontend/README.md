# CaneIQ Android app

[Project setup](../README.md) · [API](../backend/README.md) · [ML pipeline](../ml/README.md)

Installing on a phone? Start with the [farmer guide](../farmer.md). In the app, **Home → ⓘ → Farmer guide (English)** opens the same page online. The About screen reads the version and build number from the installed package.

Flutter renders the dashboard, map, camera and forecast. Riverpod manages app state, Hive persists named boundaries on the device and the HTTP service talks to FastAPI. The debug application ID is `com.example.sugar_ai`. [Signed releases](../deploy/README.md) use `in.caneiq.android` with on-device ONNX inference and direct weather requests.

## Run from Android Studio

1. Complete the [one-time setup](../README.md#quick-start). Open this `frontend/` directory in Android Studio with the Flutter and Dart plugins enabled. Set the Flutter SDK path and open `lib/main.dart`.
2. Start the [API](../backend/README.md#run) on the computer. For a virtual device, start one AVD in Device Manager. For a phone, enable USB debugging, plug it in and approve the connection.
3. In the terminal, run `adb devices`. Copy the selected device ID and substitute it for `DEVICE_ID` below.

```bash
adb -s DEVICE_ID reverse tcp:8000 tcp:8000
flutter pub get
flutter run -d DEVICE_ID
```

You can also select the same device and press Run in Android Studio after forwarding the port. The debug app uses `http://localhost:8000/api/v1`. ADB reverse connects that address on Android to the API on the host. Reapply it when reconnecting. If `adb` is missing from the shell, add your SDK’s `platform-tools` directory to PATH.

## Emulator shortcut on Linux

From the repository root, run `./run-android.sh` with the Android SDK under `$HOME/Android/Sdk` or set `ANDROID_HOME`. The script uses Bash, curl, timeout, Flutter and a backend virtual environment at `backend/venv`. It starts an x86_64 AVD with two cores and 2 GB of guest RAM. Set `CANEIQ_AVD` for a different AVD name.

The Pixel_8a shortcut applies the campus GPS preset on each run. To use a different position, change the emulator’s location and tap the map crosshair. The map search accepts a place name or `latitude, longitude`. The blue dot represents GPS. A saved polygon represents the farm. The phone build uses the phone’s own location permissions.

## Source guide

| Path | Responsibility |
| --- | --- |
| [lib/main.dart](lib/main.dart) | Initializes Hive, app theme, locales and the splash screen |
| [lib/screens/](lib/screens/) | Home, field drawing, Insights, chat, forecast and scanner flows |
| [ask_ai_screen.dart](lib/screens/ask_ai_screen.dart) | Model setup, suggested questions, progress and streamed replies in three languages |
| [farm_chat.dart](lib/services/farm_chat.dart) | Selected field, comparison across valid readings, dated satellite values and short conversation history |
| [earth_engine.dart](lib/services/earth_engine.dart) | Direct satellite requests in the signed Android app with read-only Google authorization |
| [lib/services/](lib/services/) | API requests, 30-minute in-memory caching, weather coordinates and saved boundaries |
| [lib/models/](lib/models/) | Boundaries, alert logic and localized treatment mappings |
| [lib/l10n/](lib/l10n/) | English, Marathi and Hindi ARB messages and generated localizations |
| [test/](test/) | Startup, field selection and persistence, coordinates, satellite results, scans and chat |

## Check the farmer experience

In **Ask AI**, download the optional model on a supported 64-bit Android device. With no field saved, check for five general questions. Select a field with soil moisture, a forecast and saved NDVI to see three more. A comparison appears only with at least two usable soil readings. Tap a question, check the waiting message and streamed reply, then use **Clear chat** to show the questions again. Test English, Hindi and Marathi at a narrow screen width.

For the signed app, follow [Earth Engine setup](../farmer.md#7-set-up-google-earth-engine). Save two fields, analyze one, change fields and return. Check that the original observation date is restored only for its own field. A debug build uses the local API for analysis.

## Development checks

Run from `frontend/`. Regenerate translations after editing ARB files.

```bash
flutter gen-l10n
flutter test
flutter analyze
flutter build apk --debug
```

The general debug APK is written to `build/app/outputs/flutter-apk/app-debug.apk`. The launcher builds an emulator-specific x86_64 APK. Use `flutter run` for a physical phone. The other Flutter platform folders are included as project scaffolding. Android is the verified target.
