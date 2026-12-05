# Digital Library Management System

A full-stack library management system built with **Flutter** (client), **AdonisJS 6 + TypeScript** (REST API), **MySQL** (local inventory and loans) and the **Open Library API** (bibliographic metadata and covers).

Developed for *Practice II – Digital Library Management System* (SMART Device Study Guide, Third Partial).

---

## Table of contents

1. [General description](#general-description)
2. [Objectives](#objectives)
3. [Team members](#team-members)
4. [Responsibilities and contributions](#responsibilities-and-contributions)
5. [Technologies](#technologies)
6. [Architecture and project structure](#architecture-and-project-structure)
7. [Main functionalities](#main-functionalities)
8. [Installation and configuration](#installation-and-configuration)
9. [Database configuration](#database-configuration)
10. [REST API endpoints](#rest-api-endpoints)
11. [Running the backend and frontend](#running-the-backend-and-frontend)
12. [Testing and verification](#testing-and-verification)
13. [Screenshots](#screenshots)
14. [Conclusions](#conclusions)
15. [References](#references)

---

## General description

The system lets a library manage its physical catalog and book loans:

- **Students** register, sign in, browse the local catalog, search Open Library, request loans and review their own loan history.
- **Administrators** create, edit and import books from Open Library, review users, approve or reject loan requests, register returns and read general statistics.
- **Open Library** is an external, read-only system that supplies titles, authors and cover images. Local inventory (copies) and loans always live in MySQL.

## Objectives

- Build a client–server application with a clear separation between frontend and backend.
- Expose a secure REST API with token authentication and role-based authorization (student / administrator).
- Persist users, books and loans in a relational MySQL database through versioned migrations.
- Consume a real public API (Open Library) with validation, caching, timeouts and controlled errors.
- Guarantee inventory consistency: a book can never have more approved loans than copies.
- Practice a layered architecture (routes → middleware → controller → validators → services → queries/models).

## Team members

| Full name |
|-----------|
| Diego Antúnez Ramírez |
| Karen Vazquez |
| Cristian Arturo Vargas Perez |
| Daniel Aurelio Villarreal Gallegos |
| Natalia Niebla Rosales |

## Responsibilities and contributions

| Member | Role | Responsibilities | Main contributions |
|--------|------|------------------|--------------------|
| Diego Antúnez Ramírez | Project lead and backend architect | Planning, task assignment, Git workflow and branch strategy, layered architecture of the API, integration between frontend and backend. | Repository setup and `.gitignore`; AdonisJS starter configuration; `start/routes.ts`; `library_controller.ts`; CORS and environment configuration; final integration and code review. |
| Karen Vazquez | Frontend developer | Flutter user interface, navigation between sections, user feedback (progress and errors), role-based visibility of actions. | `lib/main.dart`; `lib/features/library_page.dart` (login/register, catalog, history, requests, users, dashboard, book dialog); Material 3 theme. |
| Cristian Arturo Vargas Perez | Database designer | Entity–relationship model, data types, keys and cardinalities, MySQL setup, referential integrity and indexes. | ERD; `database/setup.sql`; migration `create_library_tables`; models `book.ts` and `loan.ts`; `demo_seeder.ts`; `library_queries.ts`. |
| Daniel Aurelio Villarreal Gallegos | Backend developer – integrations and business rules | Open Library consumption (cache, timeouts, rate spacing), loan workflow and inventory control, input validation. | `open_library_service.ts`; `loan_service.ts` (transactions and row locks); `validators/library.ts`; book import and loan endpoints; Flutter HTTP client `lib/core/api.dart`. |
| Natalia Niebla Rosales | QA and documentation | Test plan and verification cases, automated tests, functional testing of both roles, technical documentation and evidence. | `tests/unit/open_library.spec.ts`; `test/api_test.dart`; verification table; screenshots; `README.md` (installation, API endpoints, conclusions). |

## Technologies

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter 3, Dart 3, `http` package, Material 3 |
| Backend | Node.js 22, AdonisJS 6, TypeScript 5 |
| Validation | VineJS |
| ORM / Query builder | Lucid (Knex) |
| Authentication | `@adonisjs/auth` opaque access tokens (Bearer) |
| Database | MySQL 8 |
| External API | [Open Library Search API](https://openlibrary.org/dev/docs/api/search) and Covers API |
| Testing | Japa (backend), `flutter_test` (frontend) |
| Tooling | ESLint, Prettier, Git |

## Architecture and project structure

```mermaid
flowchart TD
  A[Flutter client] --> B[REST API routes /api]
  B --> C[Auth middleware - Bearer token]
  C --> D[Controller + Vine validation]
  D --> E[Services]
  E --> F[Queries and Lucid models]
  F --> G[(MySQL)]
  E --> H[Open Library API]
```

Each layer has one responsibility:

- **Routes** (`start/routes.ts`) map HTTP verbs and paths to controller actions.
- **Middleware** (`middleware.auth()`) rejects requests without a valid token (401).
- **Controller** (`library_controller.ts`) checks the role, validates input and maps domain errors to HTTP codes.
- **Validators** (`validators/library.ts`) reject invalid bodies and queries with 422.
- **Services** hold business rules: `loan_service.ts` (transactions, row locks, state transitions, computed overdue status) and `open_library_service.ts` (external calls, cache, rate spacing, timeouts).
- **Queries / Models** encapsulate database access.

### Directory tree

```text
.
├── README.md
├── .gitignore
├── database/
│   └── setup.sql                      # MySQL database + dedicated user
├── docs/screenshots/                  # Application screenshots
├── digital_library_api/               # Backend (AdonisJS 6)
│   ├── app/
│   │   ├── controllers/library_controller.ts
│   │   ├── middleware/auth_middleware.ts
│   │   ├── models/{user,book,loan}.ts
│   │   ├── queries/library_queries.ts
│   │   ├── services/{open_library_service,loan_service}.ts
│   │   └── validators/library.ts
│   ├── config/{cors,database,auth}.ts
│   ├── database/
│   │   ├── migrations/                # users, access tokens, library tables, book search indexes
│   │   └── seeders/demo_seeder.ts
│   ├── start/{routes,kernel,env}.ts
│   ├── tests/unit/{open_library,book_list_validator,loan_service}.spec.ts
│   └── .env.example
└── digital_library/                   # Frontend (Flutter)
    ├── lib/
    │   ├── core/api.dart              # HTTP client + token
    │   ├── features/library_page.dart # UI and flows
    │   └── main.dart
    ├── test/api_test.dart
    ├── android/app/src/debug/AndroidManifest.xml
    └── pubspec.yaml
```

### Entity–relationship diagram

```mermaid
erDiagram
  USERS ||--o{ LOANS : requests
  BOOKS ||--o{ LOANS : has
  USERS ||--o{ AUTH_ACCESS_TOKENS : owns
  USERS {
    int id PK
    varchar full_name
    varchar email UK
    varchar password "scrypt hash"
    varchar role "student | admin"
  }
  BOOKS {
    int id PK
    varchar title
    varchar author
    varchar external_key UK "Open Library /works/OL...W"
    varchar cover_url
    int copies "unsigned"
  }
  LOANS {
    int id PK
    int user_id FK
    int book_id FK
    enum status "pending | approved | rejected | returned"
    timestamp due_at
    timestamp returned_at
  }
```

Copies are interchangeable and tracked as a quantity. Approving a loan locks the book row (`SELECT ... FOR UPDATE`) inside a transaction and compares approved loans against `copies`, so concurrent approvals cannot overbook.

## Main functionalities

- Student registration, login and logout with access tokens.
- Role-based access control enforced on the server (the UI only hides buttons).
- Local catalog listing, detail, creation and editing (administrator).
- Open Library search with normalized results and cover images; 5-minute cache, 8-second timeout and request spacing.
- Import a book from Open Library into the local catalog, rejecting duplicates (409).
- Loan workflow: request → approve / reject → return, with a 14-day due date.
- Duplicate-request protection (409) and inventory protection (409 *No copies available*).
- Overdue loans: a loan is overdue when it is `approved`, `due_at` is in the past and `returned_at` is null. "Overdue" is computed on every request, never stored as a status. Loan lists show `isOverdue` and `daysOverdue`, administrators get an overdue report, and a student with an overdue loan cannot request another one (409 *You have overdue loans*).
- Personal loan history for students; global loan list, users list and dashboard for administrators.

## Installation and configuration

### Prerequisites

- Node.js 22+ and npm
- MySQL 8 (local install or Docker)
- Flutter SDK 3.24+ (includes Dart)
- Git

### 1. Clone the repository

```bash
git clone git@github.com:dierez00/library.git
cd library
```

### 2. Backend

```bash
cd digital_library_api
npm install
cp .env.example .env
node ace generate:key
```

Edit `.env` with your local MySQL credentials (never commit this file):

```dotenv
DB_HOST=127.0.0.1
DB_PORT=3306
DB_USER=library_app
DB_PASSWORD=<your-local-password>
DB_DATABASE=digital_library
```

### 3. Frontend

The repository includes the `web/` platform. To also target Android, generate its folder once (existing files are kept):

```bash
cd digital_library
flutter create . --project-name digital_library --platforms=android
```

Install dependencies:

```bash
cd digital_library
flutter pub get
```

## Database configuration

**Option A – local MySQL.** Run the script as an administrator after changing the password:

```bash
mysql -u root -p < database/setup.sql
```

**Option B – Docker.**

```bash
docker run -d --name digital_library_mysql \
  -e MYSQL_ROOT_PASSWORD=<root-password> \
  -e MYSQL_DATABASE=digital_library \
  -e MYSQL_USER=library_app \
  -e MYSQL_PASSWORD=<your-local-password> \
  -p 127.0.0.1:3306:3306 mysql:8.4
```

Then create the tables and demo data:

```bash
cd digital_library_api
node ace migration:run
node ace db:seed
```

Migrations, in order:

1. `create_users_table` (starter)
2. `create_access_tokens_table` (starter)
3. `create_library_tables` — adds `users.role` (default `student`), `books` and `loans` with foreign keys and indexes.
4. `add_search_indexes_to_books_table` — adds `books_title_index` and `books_author_index` (catalog sorting and search).

The demo seeder also loads 37 fictional books for testing search and pagination (`q=hobbit` matches 24, so with the default `perPage=20` it spans two pages).

To rebuild the schema and demo data from scratch (local only):

```bash
node ace migration:fresh --seed
```

Local-only demo accounts created by the seeder (refused when `NODE_ENV=production`):

| Role | Email | Password |
|------|-------|----------|
| Administrator | admin@library.test | DemoAdmin123! |
| Student | student@library.test | DemoStudent123! |

## REST API endpoints

Base URL: `http://localhost:3333/api`. Private routes require `Authorization: Bearer <token>`.

| Method | Endpoint | Purpose | Role |
|--------|----------|---------|------|
| POST | `/auth/register` | Register a student account | Public |
| POST | `/auth/login` | Sign in and receive an access token | Public |
| POST | `/auth/logout` | Revoke the current token | Authenticated |
| GET | `/users/me` | Current user profile | Authenticated |
| GET | `/users` | List users | Administrator |
| GET | `/books?q=&page=&perPage=` | Search and paginate the local catalog (see below) | Authenticated |
| GET | `/books/:id` | Book detail | Authenticated |
| POST | `/books` | Create a book | Administrator |
| PATCH | `/books/:id` | Edit a book (copies ≥ active loans) | Administrator |
| GET | `/external-books/search?q=` | Search Open Library | Authenticated |
| POST | `/books/import` | Import an Open Library work (`key`, `copies`) | Administrator |
| POST | `/loans` | Request a loan (`bookId`); 409 *You have overdue loans* if the student has any overdue loan | Student |
| GET | `/loans/me` | Own loan history, each loan with computed `isOverdue` and `daysOverdue` | Student |
| GET | `/loans` | All loans, each with computed `isOverdue` and `daysOverdue` | Administrator |
| GET | `/loans/overdue` | Overdue loans with user, book, `dueAt` and `daysOverdue` (most late first) | Administrator |
| PATCH | `/loans/:id/approve` | Approve a pending loan | Administrator |
| PATCH | `/loans/:id/reject` | Reject a pending loan | Administrator |
| POST | `/loans/:id/return` | Register a return | Administrator |
| GET | `/dashboard` | Totals of books, users, loans by status and `overdue` count | Administrator |

**`GET /books` query parameters** (all optional, validated with VineJS):

| Param | Type | Default | Rules |
|-------|------|---------|-------|
| `q` | string | — | Trimmed, max 100 chars. Case-insensitive `LIKE` match on `title` **or** `author`; `%` and `_` are matched literally. Empty means no filter. |
| `page` | integer | `1` | 1–10000 |
| `perPage` | integer | `20` | 1–100 |

Results are sorted by title (then id) and wrapped in a pagination envelope. A page past `lastPage` returns an empty `data` array. Invalid params return `422`.

```bash
curl "http://localhost:3333/api/books?q=hobbit&page=2" -H "Authorization: Bearer <token>"
```

```json
{
  "data": [{ "id": 21, "title": "Tales from Hobbit Hollow, Vol. 20", "author": "Ada Brightwater", "copies": 4, "...": "..." }],
  "meta": { "total": 24, "page": 2, "perPage": 20, "lastPage": 2 }
}
```

Example:

```bash
curl -X POST http://localhost:3333/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"student@library.test","password":"DemoStudent123!"}'
```

Overdue rules: a loan is overdue when `status = approved`, `due_at < now` and `returned_at IS NULL`; no extra status is stored in the database. `daysOverdue` counts whole days past `due_at`, with a minimum of 1 once overdue, and is `0` otherwise. Overdue loans keep counting under `approved` in the dashboard's `loans` totals; `overdue` is a subset of them.

Error codes: `401` missing/invalid token · `403` wrong role · `404` not found · `409` duplicate, no copies or overdue loans · `422` validation · `503` Open Library unavailable.

## Running the backend and frontend

**Backend** (http://localhost:3333):

```bash
cd digital_library_api
node ace list:routes
npm run dev
```

**Frontend – web** (CORS allows `http://localhost:8080`):

```bash
cd digital_library
flutter run -d chrome --web-port=8080
```

Without Chrome installed, serve it and open `http://localhost:8080` in any browser:

```bash
flutter run -d web-server --web-port=8080
```

**Frontend – Android emulator:**

```bash
flutter run --dart-define=API_URL=http://10.0.2.2:3333/api
```

Cleartext HTTP is enabled only in the debug Android manifest; use HTTPS for deployment.

## Testing and verification

The functional suite uses a dedicated MySQL database named `digital_library_test`.
Create it and a `library_test` user with password `test_only_password` and full
permissions on that database only. Copy `digital_library_api/.env.example` to
`digital_library_api/.env.test` and set `NODE_ENV=test`, `DB_DATABASE=digital_library_test`,
`DB_USER=library_test`, `DB_PASSWORD=test_only_password`, and a test-only `APP_KEY`.
Set `DB_PORT` to the port exposed by the test database (for example, `3307` if
port `3306` is already in use). Use Node.js 22 for the backend test runner.
Run migrations with `NODE_ENV=test node ace migration:run` before running tests.
The functional suite deletes data from this database; never point it at real data.
Open Library responses are mocked. `npm test` runs unit and functional suites;
`flutter test` runs the frontend suite.

```bash
cd digital_library_api && npm test && npm run typecheck && npm run lint
cd digital_library && flutter analyze && flutter test
```

Backend unit tests (Japa, 19 in total) cover the Open Library normalization, the catalog query validator (`book_list_validator.spec.ts`) and the overdue calculation (`loan_service.spec.ts`: overdue rules, `daysOverdue` rounding, returned and non-approved loans, string dates from the driver).

API verification cases (executed against MySQL 8.4 with the demo seed):

| Test | Input | Expected | Observed |
|------|-------|----------|----------|
| Login | Valid demo credentials | Token and profile | 200, profile with role |
| Authorization | Student `POST /books` | 403 | 403 *Administrator required* |
| External search | `q=the hobbit` | Normalized metadata or 503 | 200, list with covers |
| Import duplicate | Same Open Library key twice | 201 then 409 | 201, 409 *Book already imported* |
| Duplicate request | Same student and book twice | 409 | 201, 409 *Active request already exists* |
| Inventory | Approve 2 loans for a 1-copy book | 200 then 409 | 200, 409 *No copies available* |
| Return | Approved loan | Returned and capacity freed | 200 returned; next approval 200 |
| Privacy | Student `GET /loans` | 403 | 403 |
| Overdue fields | Approved loan with `due_at` forced 3 days in the past (`UPDATE loans SET due_at = NOW() - INTERVAL 3 DAY`), `GET /loans/me` and `GET /loans` | `isOverdue: true`, `daysOverdue: 3` | 200, `isOverdue: true`, `daysOverdue: 3` |
| Overdue report | Admin `GET /loans/overdue` | List with user, book and days late | 200, 1 loan with user, book, `dueAt`, `daysOverdue: 3` |
| Overdue report privacy | Student `GET /loans/overdue` | 403 | 403 *Administrator required* |
| Overdue blocks requests | Student with an overdue loan, `POST /loans` for another book | 409 | 409 *You have overdue loans* |
| Overdue in dashboard | Admin `GET /dashboard` with 1 overdue loan | `overdue: 1` | 200, `overdue: 1` |
| Overdue cleared | Return the overdue loan, then `POST /loans` again | `overdue: 0`, then 201 | 200 returned, `overdue: 0`, 201 |
| Not overdue | Pending or returned loans in `GET /loans/me` | `isOverdue: false`, `daysOverdue: 0` | 200, `false` / `0` |
| Logout | `POST /auth/logout`, then `/users/me` | 204 then 401 | 204, 401 |
| Catalog search + pagination | `GET /books?q=hobbit&page=2` | Page 2 of title/author matches | 200, 4 rows, `meta` `{total: 24, page: 2, perPage: 20, lastPage: 2}` |
| Pagination validation | `page=0`, `page=abc`, `perPage=101` | 422 | 422 with field error |
| Flutter catalog | Student and admin Catalog tab | All books listed | 37 books in one request (`perPage=100`) |

## Screenshots

Captured from the Flutter Web build (`flutter run -d web-server --web-port=8080`) against the local API and MySQL with the demo seed. The two API captures are the real JSON responses of `GET /api/books` shown in Chrome.

| Screen | Capture |
|--------|---------|
| Login | ![Login](docs/screenshots/01-login.jpg) |
| Student catalog (paginated local inventory, demo seed) | ![Catalog](docs/screenshots/02-catalog.jpg) |
| Student Open Library search | ![Search](docs/screenshots/03-search.jpg) |
| Student loan history | ![History](docs/screenshots/04-history.jpg) |
| Administrator catalog with edit actions (demo seed) | ![Admin catalog](docs/screenshots/05-admin-catalog.jpg) |
| Administrator loan requests (approve / reject / return) | ![Requests](docs/screenshots/06-requests.jpg) |
| Administrator dashboard | ![Dashboard](docs/screenshots/07-dashboard.jpg) |
| Administrator Open Library import | ![Import](docs/screenshots/08-admin-import.jpg) |
| API: catalog search and pagination (`GET /books?q=hobbit&page=2`) | ![Catalog search and pagination](docs/screenshots/09-api-books-pagination.jpg) |
| API: invalid query param rejected with 422 (`perPage=101`) | ![Pagination validation](docs/screenshots/10-api-books-validation.jpg) |

## Conclusions

- Separating the Flutter client from the AdonisJS API allowed each part to evolve and be tested independently; the frontend only knows HTTP contracts.
- Keeping business rules in services (not in the controller) made the critical logic — loan transitions and inventory locking — easy to locate, review and test.
- Database transactions with row locks are essential: without them, two simultaneous approvals could lend more copies than exist.
- Consuming an external API requires defensive design (timeouts, caching, rate spacing and controlled 503 errors) so that a third-party failure never breaks the local catalog.
- Security must be enforced on the server: hashed passwords, token authentication, role checks per request and input validation; hiding buttons in the UI is only a convenience.

## References

AdonisJS. (n.d.). *AdonisJS documentation* (Version 6). https://docs.adonisjs.com/

Flutter. (n.d.). *Flutter documentation*. Google. https://docs.flutter.dev/

Internet Archive. (n.d.). *Open Library search API*. https://openlibrary.org/dev/docs/api/search

Oracle. (n.d.). *MySQL 8.4 reference manual*. https://dev.mysql.com/doc/refman/8.4/en/

SMART Device Study Guide. (2026). *Practice II: Digital Library Management System*. https://smart-device-study-guide.vercel.app/partial-3/practice-ii/
