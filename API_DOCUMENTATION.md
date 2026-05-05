# Tutoring Manager API Documentation

This document describes the REST API for the Tutoring Manager server, including endpoints, parameters, request/response shapes, authentication, pagination and error formats.

## Authentication
- All endpoints except `/auth/**` require a JWT in the `Authorization` header:

  Authorization: Bearer <token>

- Server derives `userId` from the JWT; clients must not send `userId` in requests.
- Missing or invalid token → `401 Unauthorized`.

## Common behaviors
- Ownership: accessing or modifying resources owned by another user → `403 Forbidden`.
- Registering with an already-used email → `409 Conflict`.
- Standard JSON error envelope (see Error response below).

## Pagination
- Many list endpoints accept `page` (0-based integer) and `size` (integer) query params.
- Response for lists should include pagination metadata and an array of items.

Example query:

GET /students?page=0&size=20

## Error response

All errors use a JSON envelope similar to the project's `ErrorResponse` entity. Example:

```json
{
  "timestamp": "2026-05-03T12:00:00Z",
  "status": 401,
  "error": "Unauthorized",
  "message": "Missing or invalid token",
  "path": "/students"
}
```

## DTO Fields (exact)

The following DTOs are defined in `src/main/java/server/dto` and are used by the controllers. Field types and validation annotations are listed where available.

- `RegisterRequest` (request for `/auth/register`)
  - `firstName` (String) — `@NotBlank`
  - `lastName` (String) — `@NotBlank`
  - `email` (String) — `@Email`, `@NotBlank`
  - `password` (String) — `@NotBlank`

- `LoginRequest` (request for `/auth/login`)
  - `email` (String) — `@Email`, `@NotBlank`
  - `password` (String) — `@NotBlank`

- `AuthResponse`
  - `token` (String)
  - `userId` (Integer)

- `StudentRequest` (create/update student)
  - `firstName` (String) — `@NotBlank`
  - `lastName` (String) — `@NotBlank`
  - `phone` (String)
  - `email` (String) — `@Email` (optional)

- `StudentResponse`
  - `id` (Integer)
  - `userId` (Integer)
  - `firstName` (String)
  - `lastName` (String)
  - `phone` (String)
  - `email` (String)
  - `createdAt` (LocalDateTime)

- `TutoringClassRequest` (create/update class)
  - `name` (String) — `@NotBlank`
  - `subject` (String)
  - `hourlyRate` (BigDecimal) — `@DecimalMin("0.0")`

- `TutoringClassResponse`
  - `id` (Integer)
  - `userId` (Integer)
  - `name` (String)
  - `subject` (String)
  - `hourlyRate` (BigDecimal)
  - `createdAt` (LocalDateTime)

- `EnrollmentRequest`
  - `studentId` (Integer) — `@NotNull`
  - `classId` (Integer) — `@NotNull`
  - `enrolledAt` (LocalDate) (optional)
  - `status` (String) (optional)

- `EnrollmentResponse`
  - `id` (Integer)
  - `studentId` (Integer)
  - `classId` (Integer)
  - `enrolledAt` (LocalDate)
  - `status` (String)

- `TutoringSessionRequest`
  - `enrollmentId` (Integer) — `@NotNull`
  - `paymentId` (Integer) (optional)
  - `scheduledAt` (LocalDateTime) — `@NotNull`
  - `durationMin` (Integer) — `@Min(1)`
  - `notes` (String)

- `TutoringSessionResponse`
  - `id` (Integer)
  - `enrollmentId` (Integer)
  - `paymentId` (Integer)
  - `scheduledAt` (LocalDateTime)
  - `durationMin` (Integer)
  - `notes` (String)
  - `createdAt` (LocalDateTime)

- `PaymentRequest`
  - `totalAmount` (BigDecimal) — `@NotNull`, `@DecimalMin("0.0")`
  - `notes` (String)

- `PaymentResponse`
  - `id` (Integer)
  - `userId` (Integer)
  - `totalAmount` (BigDecimal)
  - `paidAt` (LocalDateTime)
  - `notes` (String)

- `ErrorResponse` (error body)
  - `message` (String)
  - `status` (int)
  - `timestamp` (long)

Refer to the DTO source files in `src/main/java/server/dto` for these definitions.

---

## Authentication Endpoints

-### POST /auth/register
- Purpose: Register a new user and return a JWT + userId.
- Auth: none
- Body (application/json):

```json
{
  "firstName": "Alice",
  "lastName": "Smith",
  "email": "alice@example.com",
  "password": "P@ssw0rd"
}
```

- Responses:
  - `201 Created` on success
    ```json
    { "token": "<jwt>", "userId": 123 }
    ```
  - `409 Conflict` if email already exists
  - `400 Bad Request` if body validation fails

### POST /auth/login
- Purpose: Obtain JWT for existing user.
- Auth: none
- Body:

```json
{
  "email": "user@example.com",
  "password": "P@ssw0rd"
}
```

- Responses:
  - `200 OK` on success
    ```json
    { "token": "<jwt>", "userId": 123 }
    ```
  - `401 Unauthorized` for bad credentials

---

## Students

### GET /students?page={page}&size={size}
- Purpose: List students belonging to authenticated user.
- Auth: required
- Query params:
  - `page` (optional) — integer, default 0
  - `size` (optional) — integer, default 20
- Response `200 OK`:

```json
{
  "content": [ { "id": 1, "userId": 1, "firstName": "Jane", "lastName": "Doe", "phone": "+15551234567", "email": "jane@example.com", "createdAt": "2024-01-15T10:00:00" } ],
  "totalElements": 45,
  "totalPages": 3,
  "number": 0,
  "size": 20
}
```

### GET /students/{id}
- Purpose: Get student by id (must belong to authenticated user).
- Auth: required
- Path params:
  - `id` — integer (student id)
- Responses:
  - `200 OK` — student object
  - `403 Forbidden` — student belongs to different user
  - `404 Not Found` — no such student

-### POST /students
- Purpose: Create a new student for authenticated user.
- Auth: required
- Body:

```json
{
  "firstName": "Jane",
  "lastName": "Doe",
  "phone": "+15551234567",
  "email": "jane.parent@example.com"
}
```

- Responses:
  - `201 Created` — created student (returns full student object including `id`)
  - `400 Bad Request` — validation errors

### PUT /students/{id}
- Purpose: Update existing student (must belong to user).
- Auth: required
- Body: partial or full student object (follow server validation)
- Responses:
  - `200 OK` — updated student
  - `403 Forbidden` — not owner
  - `404 Not Found`

### DELETE /students/{id}
- Purpose: Delete a student
- Auth: required
- Responses:
  - `204 No Content` — success
  - `403 Forbidden` — not owner
  - `404 Not Found`

---

## Tutoring Classes

### GET /tutoring-classes?page={page}&size={size}
- Purpose: List classes owned by authenticated user.
- Auth: required
- Query params:
  - `page` (optional) — integer, default 0
  - `size` (optional) — integer, default 20
- Response `200 OK`: pagination envelope with `TutoringClassResponse` items

### GET /tutoring-classes/{id}
- Path param: `id` — class id
- Responses: `200 OK`, `403`, `404`

-### POST /tutoring-classes
- Body:

```json
{
  "name": "Algebra I",
  "subject": "Algebra",
  "hourlyRate": 35.00
}
```

- Responses: `201 Created`, `400 Bad Request`

### PUT /tutoring-classes/{id}
- Update class fields; responses: `200 OK`, `403`, `404`

### DELETE /tutoring-classes/{id}
- Responses: `204 No Content`, `403`, `404`

---

## Enrollments

### GET /enrollments?page={page}&size={size}
- Purpose: List enrollments belonging to the authenticated user's students.
- Auth: required
- Query params:
  - `page` (optional) — integer, default 0
  - `size` (optional) — integer, default 20
- Response `200 OK`: pagination envelope with `EnrollmentResponse` items

### GET /enrollments/{id}
- Responses: `200 OK`, `403`, `404`

-### POST /enrollments
- Purpose: Enroll a student in a class.
- Body:

```json
{
  "studentId": 10,
  "classId": 5,
  "enrolledAt": "2026-05-10",
  "status": "active"
}
```

- Notes: `studentId` must belong to the authenticated user.
- Responses: `201 Created`, `400 Bad Request`, `403 Forbidden`

### PUT /enrollments/{id}
- Update enrollment details: responses `200`, `403`, `404`

### PATCH /enrollments/{id}/status?status={status}
- Purpose: Update only the enrollment status.
- Query param: `status` — string enum (e.g., `active`, `cancelled`, `pending`)
- Responses: `200 OK`, `400 Bad Request`, `403`, `404`

### DELETE /enrollments/{id}
- Responses: `204 No Content`, `403`, `404`

---

## Tutoring Sessions

### GET /tutoring-sessions?page={page}&size={size}
- Purpose: List sessions linked to authenticated user's enrollments.
- Auth: required
- Query params:
  - `page` (optional) — integer, default 0
  - `size` (optional) — integer, default 20
- Response `200 OK`: pagination envelope with `TutoringSessionResponse` items

### GET /tutoring-sessions/{id}
- Responses: `200 OK`, `403`, `404`

-### POST /tutoring-sessions
- Purpose: Schedule a new session.
- Body:

```json
{
  "enrollmentId": 7,
  "paymentId": 4,
  "scheduledAt": "2026-05-05T15:00:00",
  "durationMin": 60,
  "notes": "Bring worksheet"
}
```

- Responses: `201 Created`, `400 Bad Request`, `403 Forbidden`

### PUT /tutoring-sessions/{id}
- Update session details: `200`, `403`, `404`

### DELETE /tutoring-sessions/{id}
- Responses: `204 No Content`, `403`, `404`

---

## Payments

### GET /payments?page={page}&size={size}
- Purpose: List payments for authenticated user.
- Auth: required
- Query params:
  - `page` (optional) — integer, default 0
  - `size` (optional) — integer, default 20
- Response `200 OK`: pagination envelope with `PaymentResponse` items

### GET /payments/{id}
- Responses: `200 OK`, `403`, `404`

-### POST /payments
- Purpose: Create a payment record.
- Body:

```json
{
  "totalAmount": 70.00,
  "notes": "Payment for May sessions"
}
```

- Responses: `201 Created`, `400 Bad Request`, `403 Forbidden`

### PUT /payments/{id}
- Update payment record: `200 OK`, `403`, `404`

### DELETE /payments/{id}
- Responses: `204 No Content`, `403`, `404`

---

## Notes & Assumptions

- `userId` is always derived server-side from the JWT — clients do not include it.
- Many request/response shapes are validated server-side; fields marked optional above are best-effort guesses.
- Status enums (for enrollments, payments) should be discovered in code or by asking the backend owner.

If you want, I can:
- extract and include exact DTO fields from `src/main/java/server/dto` for every endpoint,
- provide OpenAPI/Swagger YAML from the code,
- or add curl examples for each endpoint.

---

File created: API_DOCUMENTATION.md
