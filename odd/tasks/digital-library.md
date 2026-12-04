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
- [ ] T1 Scaffold AdonisJS API starter and add custom backend files
- [ ] T2 Verify backend against MySQL (migrations, seed, routes, endpoint checks, tests)
- [ ] T3 Add Flutter client source (lib, test, pubspec, debug manifest)
- [ ] T4 README.md, .gitignore, .env.example, screenshots folder

## Acceptance criteria
- Backend builds, typechecks, migrates, seeds and answers the section-07 verification table.
- Flutter sources match the guide; instructions explain how to generate platform folders and run.
- README contains every section required by the assignment.

## Progress / evidence
(pending)
