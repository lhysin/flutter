# FocusFlow Architecture

## 1. Architecture Style
- Feature-first layered architecture with clear separation:
  - `domain`: entities and contracts
  - `data`: repository implementations
  - `application`: state orchestration and use-case level logic
  - `presentation`: widgets and UI-only behavior

## 2. State Management Choice
- **Chosen**: Riverpod (`flutter_riverpod`).
- **Why**:
  - Deterministic provider overrides for testability.
  - Explicit dependency graph and predictable state flow.
  - Easy migration path from in-memory data to remote/local persistence.

## 3. Folder Structure

```text
lib/
  app/
    app.dart
    theme/app_theme.dart
  features/
    tasks/
      domain/
        task_filter.dart
        task_item.dart
        task_repository.dart
      data/
        in_memory_task_repository.dart
      application/
        task_list_controller.dart
      presentation/
        task_home_screen.dart
main.dart
```

## 4. Dependency Injection (DI)
- DI is performed via Riverpod providers.
- Repository provider exposes `TaskRepository` contract.
- Controller provider depends on repository provider.
- UI reads controller state from provider and dispatches intents through notifier methods.

## 5. Error and State Strategy
- Controller state type: `AsyncValue<List<TaskItem>>`.
- Mandatory UI branches:
  - `loading` → progress state
  - `error` → retry CTA
  - `data(empty)` → explicit empty state
  - `data(non-empty)` → normal list state

## 6. Test Strategy

### Unit tests
- Domain invariants and controller logic:
  - add task
  - toggle completion
  - filtering
  - error propagation

### Widget tests
- Screen state rendering:
  - empty state
  - task list rendering
  - add interaction
  - filter interaction
  - error + retry path

### Integration tests (as feature complexity grows)
- End-to-end flow from launch to task completion and summary updates.

## 7. Quality Gate Per Iteration
- `flutter analyze` with warning count 0.
- `flutter test` all green.
- No feature merged without tests and docs updates.

## 8. Iteration 1 Scope in This Repo
- Implement daily task list MVP with Riverpod.
- Add unit and widget tests for core flows and states.
- Keep persistence behind repository abstraction for next iterations.
