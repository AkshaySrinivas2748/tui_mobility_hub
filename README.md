# TUI Mobility Hub

A Flutter mobility and trip-planning application built with **Clean Architecture**, **BLoC/Cubit** state management, **GetIt** dependency injection, and support for switching between **Mock** and **Live HTTP** repositories via `--dart-define`.

---

## Features

- **Server Health Gate (`HealthGatePage` & `HealthCubit`)**: Checks backend health on startup and before refreshing data, with loading, healthy, and unhealthy/retry states.
- **Popular Destinations Carousel (`DestinationsCubit`)**: Displays cities and SVG artwork (`flutter_svg`) and synchronizes destination selection with the route planner.
- **Cheapest Route Finder (`FindCheapestRoute` & `RoutePlannerCubit`)**: Computes direct and multi-leg cheapest flight itineraries using Dijkstra's algorithm, displaying total price, individual legs, coordinates, and a custom-painted route map (`CustomPaint`).
- **Live & Mock Data Switching**: Toggle between mock and live HTTP repositories at build time using `--dart-define`.
- **Custom Launcher Icons**: Configured via `icons_launcher`.

---

## Architecture & Tech Stack

- **Framework & Language**: Flutter / Dart
- **State Management**: `flutter_bloc` (`Cubit`, `BlocBuilder`, `BlocListener`)
- **Dependency Injection**: `get_it`
- **UI & Graphics**: `material_ui`, `flutter_svg`, `CustomPaint`
- **Testing**: `flutter_test`, `bloc_test`, `mocktail`

### Project Structure (`lib/`)

```text
lib/
├── main.dart
└── src/
    ├── core/
    │   ├── di/            # GetIt service locator & live/mock wiring
    │   ├── error/         # Either & Failure types
    │   └── theme/         # Light & dark AppTheme definitions
    └── features/
        ├── destinations/
        │   ├── domain/    # Entities, repository contracts, GetFlightConnections
        │   └── presentation/
        ├── route_planner/
        │   ├── domain/    # TripRoute, RouteLeg, FindCheapestRoute
        │   └── presentation/
        └── server_health/
            ├── domain/    # CheckServerHealth
            └── presentation/
```

---

## Getting Started

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Generate App Launcher Icons (Optional)

```bash
dart run icons_launcher:create
```

### 3. Run the App

#### Using Mock Data (Default)

```bash
flutter run
```

#### Using Live HTTP Backend via `--dart-define`

```bash
flutter run \
  --dart-define=USE_LIVE_API=true \
  --dart-define=API_BASE_URL=http://<your-host>:<port>
```

> **Android Cleartext HTTP Note**: If connecting over plain `http://` (such as a local network server) on Android, ensure `android:usesCleartextTraffic="true"` is enabled in `android/app/src/main/AndroidManifest.xml`.

---

## Testing & Static Analysis

Run static analysis:

```bash
flutter analyze
```

Run unit, Cubit, and widget tests:

```bash
flutter test
```

---

## Build

Build a release APK or AAB with `--dart-define` flags as needed:

```bash
flutter build apk \
  --dart-define=USE_LIVE_API=true \
  --dart-define=API_BASE_URL=https://<your-api-host>
```