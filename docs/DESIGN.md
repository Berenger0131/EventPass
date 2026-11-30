# EventPass – Campus Events & Ticketing
## Milestone 1: Design Document

---

### 1. Product Overview

#### 1.1 Problem Statement
On university campuses, student associations and clubs regularly organize academic, cultural, career, and social events. However, managing registrations and entry control is currently fragmented across informal spreadsheets, social media messages, and manual paper lists. This leads to several major issues:
- **Overbooking and capacity violations**: rooms or halls exceed authorized safety limits.
- **Ticket fraud and duplicate entry**: shared screenshots or unverified invitations used multiple times.
- **Entrance bottlenecks**: long queues at event doors while staff manually checks names off spreadsheets.
- **Unreliable network conditions**: doors and basements often have poor Wi-Fi or cellular reception, breaking cloud-only check-in tools.
- **Lost opportunities**: interested students cannot join when events fill up because there is no automated waiting list to backfill cancellations.

**EventPass** solves these problems by providing an end-to-end full-stack campus event management and ticketing platform with cryptographic QR verification, concurrency-safe reservations, an automated FIFO waiting list, and offline check-in synchronization via the Outbox pattern.

#### 1.2 Target Actors & Roles
1. **Attendee (`attendee`)**: University student or faculty member who browses campus events, registers for tickets, receives secure cryptographically signed QR tickets, and enters events.
2. **Club Organizer (`organizer`)**: Club leader or event manager who creates and manages clubs, posts events, tracks registrations, views real-time attendance, and manages door staff permissions.
3. **Door Staff (`door_staff`)**: Student or volunteer responsible for controlling access at event doors by scanning QR tickets (online or offline).
4. **Administrator (`admin`)**: Campus administration overseeing platform safety, verifying student clubs, and moderating content.

#### 1.3 User Stories (Prioritized: MoSCoW)

##### Must Have (Core Functionality - M2 / M3)
- **US01 (Must)**: As an attendee, I want to create an account and log in securely so that I can access my tickets and register for campus events.
- **US02 (Must)**: As an attendee, I want to view a paginated list of upcoming campus events and filter by category or date so that I can discover activities that interest me.
- **US03 (Must)**: As an attendee, I want to register for a limited-capacity event so that I reserve my ticket without risking overbooking.
- **US04 (Must)**: As an attendee, I want to view my issued ticket with a dynamically signed QR code even when my device is offline.
- **US05 (Must)**: As an attendee, I want to cancel my registration if I cannot attend so that my spot is released to another student.
- **US06 (Must)**: As an attendee, I want to join a waiting list when an event is full so that I can automatically receive a ticket if someone cancels.
- **US07 (Must)**: As an organizer, I want to register my student club and manage its profile.
- **US08 (Must)**: As an organizer, I want to create, edit, and publish events with a set capacity, date, venue, and description.
- **US09 (Must)**: As an organizer, I want to view live attendance stats (number registered, checked in, remaining capacity) on my dashboard.
- **US10 (Must)**: As door staff, I want to scan attendee QR codes with my camera to validate entry immediately.
- **US11 (Must)**: As door staff, I want the system to reject already used, invalid, or forged QR tickets with clear visual and audio feedback.

##### Should Have (Quality & Offline Resilience - M3 / M4)
- **US12 (Should)**: As door staff, I want to scan tickets and record check-ins even without internet connectivity (offline outbox) so that entrance queues never stall.
- **US13 (Should)**: As door staff, I want my offline check-in queue to automatically synchronize with the server as soon as connectivity resumes.
- **US14 (Should)**: As an organizer, I want to assign specific door staff members to my event so that only authorized personnel can validate entries.
- **US15 (Should)**: As an attendee, I want pull-to-refresh and offline caching on the events feed so that I can browse previously loaded events without an active connection.

##### Could Have (Enhancements - M4+)
- **US16 (Could)**: As an organizer, I want to export attendance logs to CSV for academic credit or student union auditing.
- **US17 (Could)**: As an attendee, I want to add registered events directly to my device calendar (iCal / Google Calendar).
- **US18 (Could)**: As an organizer, I want to send broadcast notifications to all registered attendees regarding schedule or venue changes.

---

### 2. Data Model & Architecture (MongoDB + Mongoose)

#### 2.1 Collections & Schemas

```
                ┌──────────────────┐
                │      Users       │
                └────────┬─────────┘
                         │
         ┌───────────────┼───────────────┐
         │ 1             │ 1             │ 1
         ▼ *             ▼ *             ▼ *
  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐
  │    Clubs    │ │   Tickets   │ │  CheckIns   │
  └──────┬──────┘ └──────▲──────┘ └──────▲──────┘
         │ 1             │ *             │ 1
         ▼ *             │               │
  ┌─────────────┐        │               │
  │   Events    ├────────┴───────────────┘
  └─────────────┘
```

##### 1. `users` Collection
Stores user identity, credentials, roles, and refresh tokens.
```typescript
interface IUser {
  _id: ObjectId;
  email: string;            // unique, lowercase, trimmed
  passwordHash: string;     // bcrypt hashed (salt rounds: 12)
  fullName: string;
  role: 'attendee' | 'organizer' | 'door_staff' | 'admin';
  studentId?: string;       // campus matriculation number
  avatarUrl?: string;
  refreshTokens: {
    tokenHash: string;      // hashed SHA-256 for secure rotation
    expiresAt: Date;
    createdAt: Date;
  }[];
  createdAt: Date;
  updatedAt: Date;
}
```

##### 2. `clubs` Collection
Campus student associations or faculties organizing events.
```typescript
interface IClub {
  _id: ObjectId;
  name: string;             // unique club name
  description: string;
  logoUrl?: string;
  category: 'academic' | 'sports' | 'arts' | 'technology' | 'social';
  ownerId: ObjectId;        // ref: users (role: organizer or admin)
  members: {
    userId: ObjectId;       // ref: users
    role: 'leader' | 'member';
  }[];
  isVerified: boolean;      // verified by campus admin
  createdAt: Date;
  updatedAt: Date;
}
```

##### 3. `events` Collection
Individual events created under a club.
```typescript
interface IEvent {
  _id: ObjectId;
  clubId: ObjectId;         // ref: clubs (indexed)
  title: string;
  description: string;
  venue: string;
  category: string;
  startDate: Date;
  endDate: Date;
  capacity: number;         // maximum allowed registrations
  registeredCount: number;  // atomic counter (guaranteed <= capacity)
  checkedInCount: number;   // atomic counter for attendance
  status: 'draft' | 'published' | 'cancelled' | 'completed';
  doorStaffIds: ObjectId[]; // ref: users allowed to scan for this event
  waitingList: {
    userId: ObjectId;       // ref: users
    joinedAt: Date;
  }[];                      // FIFO waiting list
  createdAt: Date;
  updatedAt: Date;
}
```

##### 4. `tickets` Collection
A ticket represents an attendee's confirmed reservation for an event.
```typescript
interface ITicket {
  _id: ObjectId;
  eventId: ObjectId;        // ref: events (indexed)
  userId: ObjectId;         // ref: users (indexed)
  ticketNumber: string;     // unique human-readable code: e.g. "EP-2026-X89J2"
  status: 'issued' | 'used' | 'cancelled';
  signature: string;        // HMAC-SHA256(ticketId + eventId + userId, SECRET)
  qrPayload: string;        // JSON stringified { ticketId, eventId, userId, sig }
  createdAt: Date;
  updatedAt: Date;
}
```

##### 5. `checkIns` Collection
Audit log of entry validations performed at the venue.
```typescript
interface ICheckIn {
  _id: ObjectId;
  ticketId: ObjectId;       // ref: tickets (unique: a ticket is checked in once)
  eventId: ObjectId;        // ref: events (indexed)
  attendeeId: ObjectId;     // ref: users (indexed)
  verifiedById: ObjectId;   // ref: users (door staff)
  deviceTimestamp: Date;    // client scan time (for offline sync validation)
  syncedAt: Date;           // server processing time
  isOfflineSync: boolean;   // true if synced from door staff's outbox
}
```

#### 2.2 Embed vs Reference Decisions & Justifications

1. **`users.refreshTokens` (Embedded)**:
   - *Reason*: Refresh tokens are strictly owned by a single user, lifecycle-bound to the user session, and frequently validated and pruned during authentication. Embedding ensures single-document atomic rotation and auto-revocation.
2. **`events.waitingList` (Embedded)**:
   - *Reason*: Waiting lists are ordered sequences (FIFO) tied strictly to one event. Array operations (`$push`, `$shift`/`$pull`) allow atomic queue promotion on cancellation within the event transaction.
3. **`tickets` as Separate Collection (Referenced)**:
   - *Reason*: High concurrency and high volume. Hundreds of students register independently. Embedding tickets inside `events` would cause huge document bloat, exceed MongoDB's 16MB limit, and lead to massive write conflicts under concurrent registrations.
4. **`checkIns` as Separate Collection (Referenced)**:
   - *Reason*: Serves as an immutable audit log. Decouples fast scanning operations from ticket updates, allowing offline sync batching and analytics aggregation pipelines without modifying event documents directly.

#### 2.3 Indexes & Performance Design
- `users`: `{ email: 1 }` (unique).
- `clubs`: `{ name: 1 }` (unique), `{ ownerId: 1 }`.
- `events`: `{ startDate: 1, status: 1 }` (compound index for feed sorting and filtering), `{ clubId: 1 }`, `{ "doorStaffIds": 1 }`.
- `tickets`: `{ eventId: 1, userId: 1 }` (unique compound index: a student can only register once per event), `{ ticketNumber: 1 }` (unique).
- `checkIns`: `{ ticketId: 1 }` (unique: strictly prevents duplicate entry), `{ eventId: 1, syncedAt: -1 }`.

---

### 3. API Specification & Security

#### 3.1 Error Format & Status Codes
Every API error follows a uniform JSON structure (Requirement A5):
```json
{
  "error": {
    "code": "VALIDATION_ERROR | UNAUTHORIZED | FORBIDDEN | NOT_FOUND | CONFLICT | OVERBOOKED",
    "message": "Human readable explanation",
    "details": []
  }
}
```

#### 3.2 Endpoint Table & Authorization Rules

| Method | Endpoint | Allowed Roles | Success | Error Codes | Description & Object-Level Rules |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `POST` | `/api/v1/auth/register` | Public | `201` | `400, 409` | Register attendee/organizer. Passwords hashed with bcrypt. |
| `POST` | `/api/v1/auth/login` | Public | `200` | `400, 401` | Validates credentials; returns access token (15m) + refresh token (7d). Rate limited. |
| `POST` | `/api/v1/auth/refresh` | Public | `200` | `401, 403` | Rotates refresh token (stores hash, revokes old). Concurrency safe. |
| `POST` | `/api/v1/auth/logout` | Authenticated | `200` | `401` | Revokes the provided refresh token session. |
| `GET` | `/api/v1/auth/me` | Authenticated | `200` | `401` | Returns profile of current authenticated user. |
| `GET` | `/api/v1/events` | Public | `200` | `400` | Paginated event list (limit capped at 50). Filter by category, date, search term. |
| `GET` | `/api/v1/events/:id` | Public | `200` | `404` | Event details, remaining spots, waiting list status. |
| `POST` | `/api/v1/events` | `organizer, admin` | `201` | `400, 403` | Create event. Organizer must own the target `clubId`. |
| `PUT` | `/api/v1/events/:id` | `organizer, admin` | `200` | `403, 404` | Update event. Only event's club owner or admin. |
| `DELETE`| `/api/v1/events/:id` | `organizer, admin` | `200` | `403, 404` | Cancel event. Only owner or admin. |
| `POST` | `/api/v1/events/:id/register` | `attendee` | `201` | `400, 409, 422` | Atomically reserve ticket. If full, offers waiting list. |
| `POST` | `/api/v1/events/:id/waitlist` | `attendee` | `200` | `400, 409` | Join FIFO waiting list if event capacity is reached. |
| `GET` | `/api/v1/tickets/my` | `attendee` | `200` | `401` | List tickets owned by current user. Filter by active/past. |
| `GET` | `/api/v1/tickets/:id` | `attendee, door_staff` | `200` | `403, 404` | Attendee views own ticket; door staff can inspect assigned event ticket. |
| `DELETE`| `/api/v1/tickets/:id` | `attendee` | `200` | `403, 404` | Cancel ticket. Triggers auto-promotion of next waiting list user. |
| `POST` | `/api/v1/checkin/verify` | `door_staff, organizer` | `200` | `400, 403, 409` | Validates QR HMAC signature and single-use entry. Atomic check-in. |
| `POST` | `/api/v1/checkin/sync` | `door_staff, organizer` | `200` | `400, 403` | Batch sync offline outbox scans. Idempotent check-in resolution. |
| `GET` | `/api/v1/clubs` | Public | `200` | `400` | List verified clubs. |
| `POST` | `/api/v1/clubs` | `organizer, admin` | `201` | `400, 409` | Create new club profile. |
| `GET` | `/api/v1/dashboard/events/:id`| `organizer, admin` | `200` | `403, 404` | Live analytics: registrations, checked-in count, check-in timeline. |

#### 3.3 Server Concurrency Rules
1. **No Overselling (Atomic Reservation)**:
   ```typescript
   // MongoDB atomic condition
   const updatedEvent = await Event.findOneAndUpdate(
     { _id: eventId, registeredCount: { $lt: capacity }, status: 'published' },
     { $inc: { registeredCount: 1 } },
     { new: true }
   );
   if (!updatedEvent) {
     throw new AppError('EVENT_FULL', 'Event is sold out', 409);
   }
   ```
2. **Cryptographic QR Signing & Verification**:
   The QR payload contains:
   `payload = "${ticketId}.${eventId}.${userId}.${timestamp}"`
   `signature = HMAC_SHA256(payload, process.env.TICKET_SIGN_SECRET)`
   The QR code string is `${payload}.${signature}`. For offline check-in, door staff can verify the HMAC signature locally with the cached secret / public key before adding to the sync outbox.

---

### 4. Flutter App Architecture

#### 4.1 Feature-First Clean Architecture

```
lib/
├── core/
│   ├── constants/        (colors, dimensions, endpoints)
│   ├── errors/           (failures, exceptions, error mapper)
│   ├── network/          (dio client, auth interceptor, retry logic)
│   ├── storage/          (secure storage for tokens, local database for cache)
│   ├── theme/            (typography, light/dark themes)
│   ├── utils/            (result type, qr helper, debouncer)
│   └── widgets/          (state views: loading, empty, error with retry)
├── features/
│   ├── auth/
│   │   ├── domain/       (entities, auth repository contract, use cases)
│   │   ├── data/         (auth models, datasources, auth repository impl)
│   │   └── presentation/ (auth bloc, login screen, register screen)
│   ├── events/
│   │   ├── domain/       (event entity, repository contract)
│   │   ├── data/         (event model, remote datasource, local cache datasource)
│   │   └── presentation/ (events bloc, feed screen, event details screen)
│   ├── tickets/
│   │   ├── domain/       (ticket entity, repository contract)
│   │   ├── data/         (ticket model, ticket repository impl)
│   │   └── presentation/ (ticket bloc, my tickets screen, ticket qr view)
│   ├── checkin/
│   │   ├── domain/       (checkin entity, outbox item, repository contract)
│   │   ├── data/         (scanner datasource, outbox local queue, sync repository)
│   │   └── presentation/ (scanner bloc, outbox cubit, qr scanner screen)
│   └── dashboard/
│       ├── domain/       (stats entity, repository contract)
│       └── presentation/ (dashboard cubit, organizer stats screen)
├── app.dart              (MaterialApp with GoRouter & BlocProviders)
├── injection.dart        (GetIt single composition root)
└── main.dart             (Entry point with --dart-define config)
```

#### 4.2 State Management & UI State Contract
Every screen adheres to requirement **F7**:
- **Loading State**: Circular progress indicator with skeleton loading.
- **Empty State**: Distinct informative illustration with call to action.
- **Error State**: User-friendly message with an interactive **"Réessayer" (Retry)** button.
- **Content State**: Interactive responsive UI with pull-to-refresh.

#### 4.3 Advanced Event Transformer & Optimistic Updates
- **Debounced Search**: Event search input uses `rxdart` or custom transformer with 350ms debounce and `restartable()` to drop stale queries.
- **Optimistic Ticket Cancellation**: When an attendee taps "Cancel Reservation", UI immediately marks status as cancelled and removes it from the active list. If the network call fails, the action rolls back with a Snackbar alert.

---

### 5. High-Level Architecture Diagram

```mermaid
flowchart TD
    subgraph Client["Flutter Mobile App (Clean Architecture)"]
        UI["Presentation Layer\n(Screens, Widgets, BLoC)"]
        Domain["Domain Layer\n(Entities, Use Cases, Repository Contracts)"]
        Data["Data Layer\n(Models, Repositories, Remote & Cache Datasources)"]
        Storage["Flutter Secure Storage\n(Tokens & Outbox Queue)"]
        UI --> Domain
        Data --> Domain
        Data --> Storage
    end

    subgraph Backend["Node.js + Express 5 API (TypeScript)"]
        Router["Express Routers\n(Rate Limiting & Helmet)"]
        AuthMiddleware["Auth & Object-Level RBAC Middleware"]
        Controllers["Controllers\n(Zod Input Validation)"]
        Services["Domain Services\n(Concurrency, Atomic Updates, HMAC Signing)"]
        Models["Mongoose Models\n(Indexes & Schemas)"]
        Router --> AuthMiddleware --> Controllers --> Services --> Models
    end

    subgraph Database["MongoDB Atlas"]
        Mongo[("Collections:\nusers, clubs, events,\ntickets, checkIns")]
    end

    Data -->|"HTTPS / REST (JWT Auth)"| Router
    Models --> Mongo
```

---

### 6. Implementation Plan & Milestones

| Milestone | Deliverables | Target Status |
| :--- | :--- | :--- |
| **M0** | Topic registration & GitHub repository initialized. | **Completed** |
| **M1** | Design document (`docs/DESIGN.md`), data model, API specs, architecture diagrams. | **In Progress** |
| **M2** | Walking Skeleton: End-to-end Auth (register, login, refresh, logout), first resource listed in app with 4 states, CI pipeline, API deployed. | **Next** |
| **M3** | Feature Complete: All core features (events, tickets, QR generation & scan, atomic booking, waitlist), integration tests, BLoC tests. | **Planned** |
| **M4** | Release Candidate: Offline check-in outbox sync, release APK build, demo video, final report & slides. | **Planned** |
