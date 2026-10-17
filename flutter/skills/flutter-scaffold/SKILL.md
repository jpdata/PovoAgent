---
name: flutter-scaffold
description: 'Scaffold a new Flutter project with Clean Architecture or Vertical Slice Architecture structure. Use when creating a new Flutter app, initializing project structure, setting up layers or slices, configuring DI, or bootstrapping a Flutter project from scratch.'
argument-hint: 'Project name and main features'
---

# Flutter Project Scaffolding

## When to Use
- Creating a new Flutter application from scratch.
- Setting up the initial folder structure following Clean Architecture or Vertical Slice Architecture (as chosen in the Design phase).
- Configuring dependency injection, routing, and state management base.

## Pre-Scaffold Questions

Ask the user **before starting** if any of these are undefined:
- Architecture style: Clean Architecture or Vertical Slice Architecture? If not decided, refer to the kickoff diagnostic questions.
- State management: **Riverpod 3.x + Codegen by default** (no question needed). Bloc/Cubit is a **disabled-by-default sub-option** — only ask about it if the user explicitly mentions BLoC, and only enable it with explicit user approval in the Design phase.
- Backend: does the app need a backend? Ask the user to choose between **Serverpod (Dart full-stack with codegen/ORM)**, **Dart Frog (lightweight Dart REST API)**, an **external REST/GraphQL API**, or **no backend**. If Serverpod or Dart Frog is chosen, also ask the backend structure (idiomatic, Clean Architecture, or Vertical Slice Architecture) per the `flutter-serverpod` or `flutter-dart-frog` skill.

## Procedure

### Full-Stack (Serverpod) Path

When the user selected **Serverpod** as the backend, scaffold the full stack in
one Dart workspace. Follow the `flutter-serverpod` skill for the complete
workflow.

1. **Create the workspace**
   ```bash
   serverpod create <project_name>
   ```
   Produces `<project_name>_server/`, `<project_name>_client/`, and
   `<project_name>_flutter/` under a Dart pub workspace root.

2. **Choose the backend structure** (idiomatic Serverpod / Clean Architecture /
   Vertical Slice Architecture) and set up the server's `lib/src/` accordingly
   (see the `flutter-serverpod` skill).

3. **Set up the Flutter app layers** — inside `<project_name>_flutter/lib/`,
   follow the Clean Architecture or Vertical Slice Architecture path below.
   Skip the `flutter create` step in those paths — the app already exists at
   `<project_name>_flutter/`.

4. **Add Serverpod dependencies to the app**
   - `serverpod_flutter` (client runtime + connectivity monitor)
   - the generated `<project_name>_client` package (path dependency)

5. **Create base files**
   - `lib/core/api/serverpod_client.dart` — `Client` + `FlutterConnectivityMonitor` setup
   - Wire `client` as a Riverpod `Provider` (see the `flutter-riverpod-viewmodel` skill)

6. **Verify**
   - `docker compose up -d` in the server directory.
   - `dart run bin/main.dart --apply-migrations` — server starts on :8080.
   - `serverpod generate` — no errors.
   - `flutter run -d chrome` in the flutter directory — app connects to the server.

### Full-Stack (Dart Frog) Path

When the user selected **Dart Frog** as the backend, scaffold the Flutter app
and the Dart Frog API as sibling projects. Follow the `flutter-dart-frog` skill
for the complete workflow.

1. **Create the sibling projects**
   ```bash
   flutter create <name>_app    # Flutter app
   dart_frog create <name>_api  # Dart Frog API
   ```

2. **Choose the backend structure** (idiomatic Dart Frog / Clean Architecture /
   Vertical Slice Architecture) and set up `routes/` + `lib/` accordingly (see
   the `flutter-dart-frog` skill).

3. **Set up the Flutter app layers** — inside `<name>_app/lib/`, follow the
   Clean Architecture or Vertical Slice Architecture path below.

4. **Add HTTP dependencies to the app** — `http` (preferred) or `dio`.

5. **Create base files**
   - `lib/core/api/api_client.dart` — base URL + HTTP client (defaults to `http://localhost:8080`)

6. **Verify**
   - `dart_frog dev` in the API directory — server starts on :8080.
   - `dart_frog build` — no route conflicts/rogue routes.
   - `flutter run -d chrome` in the app directory — app connects to the API.

### Clean Architecture Path

1. **Create the Flutter project**
   ```bash
   flutter create --org com.example <project_name>
   ```

2. **Set up Clean Architecture folder structure**
   ```
   lib/
   ├── core/
   │   ├── constants/
   │   ├── theme/
   │   └── utils/
   ├── data/
   │   ├── datasources/
   │   ├── models/
   │   └── repositories/
   ├── domain/
   │   ├── entities/
   │   ├── repositories/
   │   └── usecases/
   ├── presentation/
   │   ├── pages/
   │   ├── widgets/
   │   └── viewmodels/
   └── main.dart
   ```

3. **Add core dependencies to `pubspec.yaml`**
   - State management + DI (default): `flutter_riverpod`, `riverpod`, `riverpod_annotation`
   - Code generation (default): `build_runner`, `riverpod_generator`, `freezed`, `json_serializable`
   - BLoC/Cubit (`flutter_bloc`) only if explicitly enabled by the user in the Design phase
   - DI (non-Riverpod only): `get_it` + `injectable`
   - Navigation: `go_router`
   - HTTP: `http` or `dio`

4. **Create base files**
   - `lib/core/constants/api_constants.dart` — API URLs and keys
   - `lib/core/theme/app_theme.dart` — App-wide theme definition
   - `lib/main.dart` — App entry point wrapping the app in `ProviderScope` (Riverpod DI) and setting up the router
   - If the project is explicitly non-Riverpod: `lib/core/utils/injection.dart` — DI container setup (`get_it` + `injectable`)

5. **Create test mirrors**
   ```
   test/
   ├── data/
   ├── domain/
   └── presentation/
   integration_test/
   ```

6. **Verify**
   - Run `flutter pub get` — no errors.
   - Run `flutter analyze` — no issues.
   - Confirm `domain/` has zero Flutter imports.

### Vertical Slice Architecture Path

1. **Create the Flutter project**
   ```bash
   flutter create --org com.example <project_name>
   ```

2. **Set up VSA folder structure**
   ```
   lib/
   ├── features/
   │   └── <feature_name>/
   │       ├── presentation/
   │       │   ├── pages/
   │       │   ├── widgets/
   │       │   └── viewmodel/
   │       ├── domain/
   │       │   ├── entities/
   │       │   └── usecases/
   │       ├── data/
   │       │   ├── models/
   │       │   └── datasources/
   │       └── <feature>_module.dart
   ├── shared/
   │   ├── kernel/
   │   ├── ui/
   │   ├── routing/
   │   └── di/
   ├── contracts/
   │   └── events/
   └── main.dart
   ```

3. **Add core dependencies** (same as CA path)

4. **Create base files**
   - `lib/shared/routing/app_router.dart` — App-level router
   - `lib/main.dart` — Composes all slice modules inside `ProviderScope` (Riverpod DI)
   - If the project is explicitly non-Riverpod: `lib/shared/di/injection.dart` — Shared DI setup (`get_it` + `injectable`)

5. **Create test mirrors**
   ```
   test/
   ├── features/
   │   └── <feature_name>/
   └── shared/
   ```
   - One test folder per feature slice.

6. **Verify**
   - Run `flutter pub get` — no errors.
   - Run `flutter analyze` — no issues.
   - Confirm no slice imports another slice directly.

## Decoupling Validation

### Clean Architecture
- `domain/` must contain only pure Dart (no `package:flutter` imports).
- `data/` implements interfaces from `domain/`. No imports from `presentation/`.
- `presentation/` accesses `domain/` only through use cases or ViewModels.

### Vertical Slice Architecture
- No slice imports another slice's widgets, viewmodels, or data sources.
- Cross-slice communication uses `contracts/events/` only.
- `shared/` contains only infrastructure (routing, theming, DI setup).
- Each slice can be compiled independently.

## Create Initial Project Context

After the scaffold structure compiles and is verified, create both project context files at the project root:

1. Generate `PROJECT_CACHE.md` from `templates/project-cache.md`. Explain the actual project purpose and the scaffolded areas: what each contains, why it exists, its ownership, how layers/slices and app/backend units relate, and the intended dependency, routing, and data flows. Document real contracts, boundaries, and current constraints. Distinguish implemented scaffold from planned feature behavior; do not invent unimplemented domain details.
2. Add a compact navigation index for important entry points, configuration, and directories. Keep it secondary to the semantic explanation; do not add approximate file counts, expiration metadata, assessment IDs, or a change log.
3. Generate `PROJECT_HISTORY.md` from `templates/project-history.md` with an initial dated entry for the project scaffold and its approved architecture choices, linking relevant intake/design documents when available.

The cache describes the current system and is revised in place when implementation materially changes its structure or meaning. The history records only notable events, decisions, and changes and is not read for routine tasks.

## Reference
- Refer to `conventions.md` in the project root for Flutter conventions.
