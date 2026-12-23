# TUI Mobility Hub – Flutter Assessment

A Flutter implementation for the supplied TUI Mobility Hub challenge.

## Included
- GET `/connections` and `/cities` integration.
- Dynamic city dropdowns and swipeable destination carousel.
- Dijkstra shortest-price route calculation (implemented in Flutter).
- Ordered flight legs, total price and route map using supplied coordinates.
- Loading, API error, retry and no-route states.
- Unit tests for route calculation and JSON parsing.
- Company-provided API source and city SVG assets in `api/`.

## Requirements
- Flutter SDK (stable), Dart SDK included with Flutter.
- Android Studio / Android SDK.
- Python 3 for the supplied local API.

## 1. Start the supplied API (Windows)
Open Command Prompt in the project root:

```bat
cd api
py simple_server.py
python -m uvicorn main:app --host 0.0.0.0 --port 8000
```

Keep this terminal open. Test:
- http://localhost:8000/health
- http://localhost:8000/connections
- http://localhost:8000/cities

The Android emulator reaches the host computer through `http://10.0.2.2:8000`.
For a physical phone, use your computer's LAN IP and pass it as `API_BASE_URL`.

## 2. Run the Flutter app
Open this project folder in Android Studio, wait for Gradle sync, then run on an Android emulator.

Or from a terminal at the project root:

```bash
flutter pub get
flutter run
```

Override the API URL if needed:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

For a physical device on the same Wi-Fi:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000
```

Replace the example IP with your computer's actual LAN IP.

## 3. Verify
```bash
flutter analyze
flutter test
```

## Architecture
- `domain/`: entities, repository contract and route-finding use case.
- `data/`: HTTP data source, JSON models and repository implementation.
- `presentation/`: screen and reusable widgets.
- `core/`: environment configuration.


