# flutter_mobile_frontend

A Flutter mobile frontend for the Tutoring Manager API.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Tutoring Manager Frontend

This app consumes the Tutoring Manager REST API described in `API_DOCUMENTATION.md`.
It includes complete flows for:

- authentication (`/auth/register`, `/auth/login`)
- student CRUD (`/students`)
- class CRUD (`/tutoring-classes`)
- enrollment CRUD + status patch (`/enrollments`, `/enrollments/{id}/status`)
- session CRUD (`/tutoring-sessions`)
- payment CRUD (`/payments`)
- grouped payment flow: select multiple unpaid sessions and pay them together

Quick start:

- Edit `lib/services/api_client.dart` and set `baseUrl` to your backend URL.
- Install dependencies:

```bash
flutter pub get
```

- Run the app (emulator or device):

```bash
flutter run
```

Notes:

- For the Android emulator use `http://10.0.2.2:8080` if your server runs on localhost:8080.
- For desktop simulator / web / physical device, use your backend host IP or domain.
- The app stores JWT in memory only (for simplicity).

Files added:

- `lib/services/api_client.dart` — full API client for all entities
- `lib/models/` — DTO models for API responses
- `lib/screens/login_screen.dart` — login/register screen
- `lib/screens/home_screen.dart` — tabbed CRUD app (Students, Classes, Enrollments, Sessions, Payments)
- `API_USAGE.md` — detailed behavior and endpoint mapping

## Clone and run

1. Clone the repository:

```bash
git clone <your-repo-url>
cd flutter_mobile_frontend
```

2. Configure backend URL

Open `lib/services/api_client.dart` and set `baseUrl` to your Tutoring Manager server. Examples:

- Android emulator (local backend): `http://10.0.2.2:8080`
- Desktop/simulator: `http://localhost:8080`
- Physical device: `http://<your-machine-ip>:8080`

3. Install dependencies and run

```bash
flutter pub get
flutter run
```

4. Notes

- For Android emulators use `10.0.2.2` to access a server on your host.
- If you plan to run on iOS simulator or device, make sure the backend is reachable from the device.
- The app stores the JWT in memory only; add secure storage for production.

