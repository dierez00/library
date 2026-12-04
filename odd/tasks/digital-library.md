# Feature: Digital Library Management System (Practice II)

## Objective
Build the Digital Library Management System from the SMART Device Study Guide (Partial 3, Practice II):
Flutter client + AdonisJS 6 REST API + MySQL + Open Library API, delivered as a GitHub repository.

## Scope
- `digital_library_api/` — AdonisJS 6 API starter (Lucid, Vine, access tokens) plus the guide's custom files.
- `digital_library/` — Flutter client (http package) with the guide's custom files.
- Root `README.md`, `.gitignore`, `.env.example`, MySQL setup instructions, screenshots folder.

## Constraints
- No real secrets committed; `.env` stays local; demo credentials are local-only test values from the guide.
- Flutter SDK is not installed on this machine: Flutter code cannot be compiled or tested here.
- Team: Diego Antúnez Ramírez, Karen Vazquez, Cristian Arturo Vargas Perez, Daniel Aurelio Villarreal Gallegos, Natalia Niebla Rosales. Responsibilities in README are a proposed split, to be confirmed by the team.
- Commits are authored only by the local git identity; each member must push their own commits as contribution evidence (never fabricate authorship).

## TDD
Mode: off (no project/session configuration enables it). Functional checks: `node ace test`, `npm run typecheck`, `npm run lint`, manual API checks against MySQL in Docker.

## Tasks
- [x] T1 Scaffold AdonisJS API starter and add custom backend files
- [x] T2 Verify backend against MySQL (migrations, seed, routes, endpoint checks, tests)
- [x] T3 Add Flutter client source (lib, test, pubspec, debug manifest)
- [x] T4 README.md, .gitignore, .env.example, screenshots folder

## Acceptance criteria
- Backend builds, typechecks, migrates, seeds and answers the section-07 verification table.
- Flutter sources match the guide; instructions explain how to generate platform folders and run.
- README contains every section required by the assignment.

## Progress / evidence
- T1/T2: commit 6eb5159. `npm run typecheck`, `npm run lint`, `node ace test` (1 passed), `migration:run`, `db:seed` OK on MySQL 8.4 (Docker). All section-07 verification cases observed with expected codes.
- T3: commit c0ccf56 + platform commit. Flutter 3.50.1 installed in ~/development/flutter: `flutter analyze` 0 errors (2 deprecation infos on material.dart import), `flutter test` 2 passed; web app run and exercised in browser.
- T4: README, database/setup.sql, 8 screenshots in docs/screenshots captured from the running web app.
- Engram mirror: pending.

## Next step
Team members push their own commits; push branch and open a PR to main (user decision). Android platform folder not generated (Android SDK not installed).
