# TUI Mobility Hub — Submission Notes

## Overview

This Flutter app loads cities and flight connections from the supplied local API, lets the user choose an origin and destination, and displays the lowest-price route with its legs and a map. Route calculation runs in Flutter; the API serves data only.

## Project structure and architecture

The Dart app uses a small layered structure under `lib/`:

- `core/config/` — `AppConfig` reads `API_BASE_URL` from a Dart compile-time define.
- `domain/entities/` — `City`, `FlightConnection`, `GeoPoint`, and `RouteResult` represent app data without HTTP or widget concerns.
- `domain/repositories/` — `TripRepository` defines the data access contract.
- `domain/usecases/` — `FindCheapestRoute` contains the route search and its priority queue.
- `data/datasources/` — `TripRemoteDataSource` makes HTTP requests, checks status and response shape, and converts JSON records.
- `data/models/` — `CityModel` and `ConnectionModel` parse API records into domain entities.
- `data/repositories/` — `TripRepositoryImpl` delegates city and connection requests to the remote data source.
- `presentation/screens/` — `TripPlannerScreen` loads data, manages selection and search state, calls the route use case, and renders results.
- `presentation/widgets/` — the destination carousel and route map are reusable UI components.

At startup, the screen creates the remote data source and repository, then loads cities and connections concurrently. Data flows from the HTTP data source through the repository to the screen; the screen calls the domain use case when a route is requested. The UI uses `material_ui`, `flutter_map`, `latlong2`, and `flutter_svg` for its interface, map, and destination artwork.

Other relevant folders:

- `api/` — the provided local API implementations, connection dataset, and city SVG assets. The API exposes data endpoints; it does not calculate routes.
- `test/` — Flutter widget tests.
- `android/`, `ios/`, `web/`, `windows/`, `linux/`, and `macos/` — Flutter platform runners and configuration.

## Route algorithm

`FindCheapestRoute` models each connection as a directed edge weighted by its price. It builds an adjacency map keyed by each edge's `from` city, then runs Dijkstra's algorithm from the departure city. The implementation stores best known prices in a `Map<String, double>`, predecessor edges in a map, and settled cities in a `Set<String>`. Its custom `PriorityQueue` is a binary min-heap backed by a `List`; it has no decrease-key operation, so a better distance adds a new queue entry. When an entry is removed, already-visited cities are skipped. Negative prices throw `ArgumentError`, as Dijkstra requires non-negative edge weights.

When the destination is settled, the search stops. The predecessor edges are followed backwards from destination to departure and reversed to produce ordered flight legs. The result contains those legs and the accumulated total price. An unreachable destination returns `null`; identical departure and destination returns an empty route with price zero. The screen separately asks users to choose different cities before searching.

Let **V** be the number of cities represented in the graph and **E** the number of connections. Building the adjacency map takes **O(E)** expected time and **O(V + E)** space. Each reachable vertex is settled once and its outgoing edges are scanned once. With lazy duplicate queue entries, there can be O(E) insertions and removals; heap operations cost O(log(E + 1)). Thus the worst-case route search takes **O(V + E log(E + 1))** expected time, including adjacency construction, and **O(V + E)** auxiliary space. Hash map and set operations are treated as expected O(1). These bounds describe this implementation, which uses a custom binary heap rather than a decrease-key priority queue.

## Connections, costs, legs, and display

Each connection record is parsed into a directed `FlightConnection` with `from`, `to`, numeric price converted to `double`, and optional endpoint coordinates. Missing or non-numeric coordinates are treated as unavailable; missing required city names or a non-numeric price cause a `FormatException`. City image paths are resolved against the configured API base URL unless already absolute.

The selected route's total is the sum of its connection prices. Its ordered `legs` drive the journey details and route polylines. A one-leg result is labelled direct; longer results show each connection in order. Map markers and lines are drawn where coordinates exist, with a fallback message when the route has no usable coordinates. Prices are shown in API price units; the app does not assign a currency.

## Decisions and trade-offs

- Dijkstra is suitable for minimizing additive, non-negative connection prices and is implemented locally, as required by the API contract.
- The heap is implemented in the use-case file to avoid another dependency. Lazy duplicate entries keep the code simple but can use O(E) queue space in the worst case.
- Coordinates are optional, allowing route results to remain usable when records omit map data; map rendering can therefore be partial or unavailable.
- API requests have a 20-second timeout and check HTTP status and top-level response shape. The UI provides loading, error/retry, and no-route states. The current data source uses a default `http.Client` and does not retry automatically.
- The local map uses OpenStreetMap tiles, so map tiles require network access. The app does not implement tile caching or offline maps.

## Tests and validation

The checked-in `test/widget_test.dart` contains one widget smoke test: it pumps `TuiMobilityApp` and checks that the app title is shown. There are currently no checked-in unit tests for Dijkstra route cases or JSON/data parsing, despite those tests being mentioned in the project README.

The user reports that both Flutter validations completed successfully:

- `flutter analyze` — reported working successfully by the user; not independently completed in this session.
- `flutter test` — reported working successfully by the user; not independently completed in this session.

## If more development time were available

- Add focused unit tests for direct, multi-leg, cheapest-of-alternatives, unreachable, same-city, and negative-price route cases.
- Add JSON parsing tests for valid records, missing required fields, malformed coordinates, and relative versus absolute image URLs.
- Inject the repository or data source into the screen to make loading, errors, and selection flows easier to test without a live API.
- Validate malformed individual list entries more explicitly and provide a clearer user-facing error when data cannot be parsed.
- Improve target-specific API configuration and document the selected runtime URL for each launch target.
- Add map tile caching or an offline fallback if offline use is a requirement.

## API URL configuration

`lib/core/config/app_config.dart` defaults to `http://192.168.1.11:8000`. The supplied local API documentation uses `http://localhost:8000` for desktop and iOS simulator, and `http://10.0.2.2:8000` for the Android emulator. The project default therefore differs from those documented local defaults. Override it at build/run time with `--dart-define=API_BASE_URL=<base-url>`.
