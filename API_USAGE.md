# Mobile Frontend — API Usage Guide

This document explains how the Flutter app maps UI actions to the Tutoring Manager API.

## 1. Architecture

- API service: `lib/services/api_client.dart`
- Data models: `lib/models/`
- Screens:
  - `lib/screens/login_screen.dart`
  - `lib/screens/home_screen.dart`

Authentication state is managed in memory by `ApiClient` (`token`, `userId`) and attached to all protected requests as:

`Authorization: Bearer <token>`

## 2. Base URL Configuration

Set `baseUrl` in `lib/services/api_client.dart`:

- Android emulator local backend: `http://10.0.2.2:8080`
- Linux/macOS/Windows desktop simulator: often `http://localhost:8080`
- Real device: `http://<your-machine-lan-ip>:8080`

## 3. Endpoint Coverage

### Auth

- Register: `POST /auth/register`
- Login: `POST /auth/login`

Both store JWT in memory after success.

### Students (CRUD)

- List: `GET /students?page=0&size=20`
- Create: `POST /students`
- Update: `PUT /students/{id}`
- Delete: `DELETE /students/{id}`

### Classes (CRUD)

- List: `GET /tutoring-classes?page=0&size=50`
- Create: `POST /tutoring-classes`
- Update: `PUT /tutoring-classes/{id}`
- Delete: `DELETE /tutoring-classes/{id}`

### Enrollments (CRUD + status patch)

- List: `GET /enrollments?page=0&size=100`
- Create: `POST /enrollments`
- Update: `PUT /enrollments/{id}`
- Status only: `PATCH /enrollments/{id}/status?status=<status>`
- Delete: `DELETE /enrollments/{id}`

### Sessions (CRUD)

- List: `GET /tutoring-sessions?page=0&size=200`
- Create: `POST /tutoring-sessions`
- Update: `PUT /tutoring-sessions/{id}`
- Delete: `DELETE /tutoring-sessions/{id}`

### Payments (CRUD)

- List: `GET /payments?page=0&size=100`
- Create: `POST /payments`
- Update: `PUT /payments/{id}`
- Delete: `DELETE /payments/{id}`

## 4. Grouped Payment Flow (Core Requirement)

Implemented in the Payments tab:

1. Load unpaid sessions (`paymentId == null`).
2. User selects multiple sessions with checkboxes.
3. App estimates group total using:
   - enrollment -> class
   - class hourly rate
   - session duration
4. App creates one payment record using `POST /payments`.
5. For each selected session, app updates `paymentId` via `PUT /tutoring-sessions/{id}`.

This effectively marks all selected sessions as paid by the same payment.

## 5. UI Mapping

- Login/Register screen:
  - user sign in/up
- Home tabs:
  - Students
  - Classes
  - Enrollments
  - Sessions
  - Payments (group payment action)

## 6. Validation & Error Handling

- API errors are surfaced with HTTP code and response body in a snackbar or error text.
- Date parsing expects:
  - Enrollment date: `YYYY-MM-DD`
  - Session date-time: `YYYY-MM-DD HH:MM:SS` (or ISO-like parseable values)

## 7. Security Note

JWT is in-memory only for now. For production:

- store token in secure storage
- add token refresh/expiry handling
- centralize auth failure redirect (e.g., auto logout on `401`)
