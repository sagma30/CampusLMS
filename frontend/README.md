# CampusLMS — Flutter Frontend

Android-first Flutter client for **CampusLMS** (MET Institute of Management), built with Dart and Material Design. It connects to the Spring Boot REST & WebSocket/STOMP backend for authenticated Student, Teacher, and Administrator workflows.

## Tech Stack

- **Flutter / Dart** (`sdk: ^3.13.5`)
- **`http` & `http_parser`** — REST/JSON client, multipart uploads, and binary file downloads
- **`file_picker`** — Native document selection (PDF, DOC, DOCX, PPT, PPTX; max 20 MB)
- **`stomp_dart_client`** — Real-time attendance updates over WebSocket/STOMP
- **`flutter_test` & `flutter_lints`** — Unit, widget, and integration tests + static analysis

## Directory Structure

```text
frontend/lib/
├── main.dart                       # App entrypoint & role-based login routing
├── main_timetable_preview.dart     # Standalone timetable UI preview entrypoint
└── src/
    ├── core/
    │   ├── config/api_config.dart          # API & WebSocket URL resolution (--dart-define)
    │   ├── network/                        # ApiClient, exceptions, WebSocketService
    │   ├── security/token_storage.dart     # Token storage abstraction (currently in-memory)
    │   ├── services/                       # Document picker & file download services
    │   └── theme/                          # Colors, typography, scroll behavior
    ├── features/
    │   ├── admin/                          # Overview, user provisioning, academic structure, curriculum, deadline extensions
    │   ├── assignments/                    # Student submission/replacement & teacher creation/review
    │   ├── attendance/                     # Student overview/history & teacher roster/marking
    │   ├── auth/                           # Shared login & password-reset UI preview flow
    │   ├── courses/                        # Student enrolled courses & unit views
    │   ├── dashboard/                      # Student & Teacher dashboards
    │   ├── materials/                      # Study materials UI (mock-backed)
    │   ├── navigation/                     # Student, Teacher & Admin IndexedStack shells
    │   ├── profile/                        # Student & Teacher profile repositories/models
    │   └── timetable/                      # Timetable UI (mock-backed)
    └── shared/widgets/                     # Reusable cards, badges, progress ring, headers
```

## Setup & Running

### Prerequisites
- Flutter SDK compatible with Dart `^3.13.5`
- Running CampusLMS backend (default port `8080`)
- Android Emulator, physical device, or Chrome

### Install Dependencies

```bash
cd frontend
flutter pub get
```

### Run Against Local Backend

Default URLs are selected automatically by `ApiConfig`:
- **Android Emulator:** `http://10.0.2.2:8080/api` and `ws://10.0.2.2:8080/ws`
- **Web / Desktop:** `http://localhost:8080/api` and `ws://localhost:8080/ws`

```bash
# Android emulator
flutter run

# Chrome / Web
flutter run -d chrome

# Custom backend URL
flutter run \
  --dart-define=API_BASE_URL=https://your-backend-host/api \
  --dart-define=API_WS_URL=wss://your-backend-host/ws
```

## Testing & Static Analysis

```bash
cd frontend
flutter analyze
flutter test
```

## Current Notes

- `InMemoryTokenStorage` keeps JWTs in memory only; sessions reset on app restart.
- Forgot Password / OTP Reset screens, Study Materials, and Timetable screens are currently UI/mock-backed pending backend integration.
- Android release builds currently use the default debug signing config in `android/app/build.gradle.kts`.
