# HabitFlow - Architecture Document

## 1. Architectural Pattern
We follow **Clean Architecture** combined with **Feature-first** packaging. This ensures scalability, testability, and separation of concerns.

### Layers
1.  **Presentation Layer (UI)**: Widgets, State Notifiers (Controllers). Depends on *Domain*.
2.  **Domain Layer (Business Logic)**: Entities, UseCases, Repository Interfaces. Pure Dart code. *No external dependencies.*
3.  **Data Layer (Infrastructure)**: Repository Implementations, Data Sources (API/DB), DTOs (Models). Depends on *Domain*.

## 2. Tech Stack

| Category | Choice | Reason |
| :--- | :--- | :--- |
| **Language** | Dart 3+ | Records, Patterns, Null Safety. |
| **Framework** | Flutter | Cross-platform UI. |
| **State Management** | **Riverpod (Generator)** | Compile-time safety, no context dependency, great testability. |
| **Routing** | **GoRouter** | Declarative routing, deep linking support. |
| **Local DB** | **Drift (SQLite)** | Type-safe SQL, reactive streams. |
| **Immutability** | **Freezed** | Union types, copyWith, equality. |
| **DI** | **Riverpod** | Solves DI naturally via Providers. |
| **Testing** | Mocktail | Simple mocking for TDD. |

## 3. Folder Structure (Feature-first)

```
lib/
├── src/
│   ├── core/                  # Shared kernels
│   │   ├── config/            # Env variables, theme
│   │   ├── error/             # Failure classes
│   │   ├── utils/             # Date formatters, etc.
│   │   └── widgets/           # Generic UI components (Buttons, Inputs)
│   ├── features/
│   │   ├── habit/             # Feature: Habit Management
│   │   │   ├── data/          # Repositories, DTOs, DataSources
│   │   │   ├── domain/        # Entities, Repository Interfaces, UseCases
│   │   │   └── presentation/  # Widgets, Controllers (Providers)
│   │   ├── routine/           # Feature: Routine Execution
│   │   └── analytics/         # Feature: Stats & Charts
│   └── app.dart               # App Entry point (MaterialApp)
└── main.dart                  # Execution entry point
```

## 4. State Management Strategy (Riverpod)

- **Providers**: Use `@riverpod` code generation.
- **Controller Pattern**:
  - `AsyncNotifier<T>` for complex state (Loading/Error/Data).
  - UI listens to state and reacts (rebuilds).
  - Logic resides in the Notifier, NOT in the UI.

## 5. Testing Strategy

### A. Unit Tests (Domain & Data)
- **Target**: UseCases, Repository Implementations, Utility functions.
- **Tools**: `test`, `mocktail`.
- **Goal**: 100% coverage for business logic.

### B. Widget Tests (Presentation)
- **Target**: Individual Screens, Complex Components.
- **Approach**: Pump widget, interact, verify state changes.
- **Mocking**: Override Riverpod providers to inject mock states.

### C. Integration Tests
- **Target**: Critical User Flows (e.g., "Create a Habit -> See it on Dashboard").
- **Tools**: `integration_test` package.

## 6. Code Style & Quality
- **Linter**: `flutter_lints` (strict).
- **Format**: `dart format` (120 chars).
- **CI/CD**: GitHub Actions (Analyze -> Test -> Build).
