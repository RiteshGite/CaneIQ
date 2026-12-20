# CaneIQ API

[Project overview](../README.md) · [Android client](../frontend/README.md) · [ML pipeline](../ml/README.md)

FastAPI serves weather, soil moisture, field analysis, leaf screening and a separate chat endpoint for local development. Run commands from `backend/` so the default model and credential paths resolve correctly.

## Which features use this API?

The [Android release](../farmer.md) works without a running Python server. It calls Open-Meteo directly and processes leaf images and optional Qwen chat on the phone. The chat suggestions and waiting message live in the [Flutter screen](../frontend/lib/screens/ask_ai_screen.dart). The Android chat does not call `/chat`.

For satellite analysis in the signed APK, users [sign in to Google](../farmer.md#7-set-up-google-earth-engine) with their own project access. Changing this server’s credentials has no effect on phone sign-in. The debug client uses the local API for weather, leaf scans and satellite analysis.

## Installation

Use Python 3.12. The following setup installs CPU builds of PyTorch on Linux before resolving the remaining pinned dependencies. For a CUDA environment, install compatible Torch 2.10.0 and Torchvision 0.25.0 builds instead.

```bash
python3.12 -m venv venv
venv/bin/python -m pip install --upgrade pip
venv/bin/python -m pip install torch==2.10.0 torchvision==0.25.0 --index-url https://download.pytorch.org/whl/cpu
venv/bin/python -m pip install -r requirements.txt
cp -n .env.example .env
```

## Configuration

Edit the local `.env`. Restart the server after changes.

| Variable | Purpose |
| --- | --- |
| `MODEL_PATH` | Included six-class state dictionary under `saved_models/` |
| `GEMINI_API_KEY` | Enables the chat endpoint. Without it, chat returns HTTP 503. |
| `GEMINI_MODEL` | Model identifier used for chat. Choose a model available to your key. |
| `GEE_PROJECT_ID` | Your Earth Engine-enabled Google Cloud project |
| `GEE_JSON_PATH` | Service account JSON path. Use `GEE_SERVICE_ACC.json` here or an absolute path outside Git. |

Grant the service account access to the project and Earth Engine. With no credentials the startup log may report an Earth Engine initialization error. Local leaf analysis and independent weather calls remain usable. Keep private keys and tokens out of Flutter, Git and screenshots.

## Run

```bash
venv/bin/python -m uvicorn main:app --host 127.0.0.1 --port 8000
```

Open [Swagger UI](http://127.0.0.1:8000/docs) to try requests. Run the following from a second terminal in `backend/`.

```bash
curl http://127.0.0.1:8000/
curl 'http://127.0.0.1:8000/api/v1/current-weather?lat=19.99&lon=73.91'
curl -F 'file=@../ml/external_images/Healthy Leaves.png' http://127.0.0.1:8000/api/v1/diagnose
```

## API reference

All routes below use the `/api/v1` prefix.

| Method and path | Input | Result |
| --- | --- | --- |
| GET `/current-weather` | `lat`, `lon` | Temperature, humidity, cloud cover, wind and surface soil moisture |
| GET `/soil-moisture` | `lat`, `lon` | Soil moisture values |
| GET `/risk-assessment` | `lat`, `lon`, `planting_date` as YYYY-MM-DD | Rule-based risk and irrigation flags |
| POST `/analyze-health` | JSON polygon as shown below | Mean NDVI, status, observation date and optional map URL |
| POST `/diagnose` | Multipart image in `file` | Success with disease and confidence, or a warning or rejection |
| POST `/chat` | JSON with `question`, `lat` and `lon` | Gemini answer |

A polygon uses **longitude first**. Close the outer ring by repeating its first coordinate.

```json
{"coordinates":[[[73.85,18.52],[73.852,18.52],[73.852,18.522],[73.85,18.52]]]}
```

## How to interpret results

- [Satellite analysis](services/gee_service.py) selects a recent Sentinel-2 scene filtered for cloud cover and computes mean NDVI at 10 m scale. Values below 0.4 are labeled stressed. A missing tile permission can leave `map_url` null while the field summary remains available. A field average cannot identify a specific disease.
- [Leaf inference](services/ai_diagnosis.py) checks image quality and uses [224 × 224 RGB preprocessing](utils/image_utils.py). A confidence below 65% returns a warning. Labels in model order are Deficiencies, Healthy, Mawa, Pest infestation, Rust and Smut.
- [Chat](services/chat_services.py) combines the question with weather and local crop guidance. Internet access is needed for cloud features.

The server binds to loopback for local development. Use ADB reverse to connect Android. It has no production authentication layer.
