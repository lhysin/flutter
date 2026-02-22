# Ralph - Architecture Design Document

## 1. 폴더 구조 (Folder Structure)

```
ralph/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── app.dart                     # MaterialApp configuration
│   │
│   ├── core/                        # Core utilities & constants
│   │   ├── constants/
│   │   │   ├── app_colors.dart      # Color palette
│   │   │   ├── app_typography.dart  # Typography styles
│   │   │   ├── app_spacing.dart     # Spacing constants
│   │   │   └── app_durations.dart   # Animation durations
│   │   ├── theme/
│   │   │   ├── app_theme.dart       # ThemeData configuration
│   │   │   └── dark_theme.dart      # Dark mode theme
│   │   ├── utils/
│   │   │   ├── date_utils.dart      # Date/time helpers
│   │   │   └── string_utils.dart    # String helpers
│   │   └── extensions/
│   │       ├── context_extensions.dart
│   │       └── datetime_extensions.dart
│   │
│   ├── data/                        # Data layer
│   │   ├── models/                  # Data models
│   │   │   ├── task_model.dart
│   │   │   ├── subtask_model.dart
│   │   │   └── category_model.dart
│   │   ├── repositories/            # Repository implementations
│   │   │   ├── task_repository.dart
│   │   │   └── category_repository.dart
│   │   └── datasources/             # Local data sources
│   │       └── local/
│   │           ├── task_local_datasource.dart
│   │           └── hive_database.dart
│   │
│   ├── domain/                      # Domain layer
│   │   ├── entities/                # Domain entities
│   │   │   ├── task.dart
│   │   │   ├── subtask.dart
│   │   │   └── category.dart
│   │   ├── repositories/           # Repository interfaces
│   │   │   ├── i_task_repository.dart
│   │   │   └── i_category_repository.dart
│   │   └── usecases/               # Business logic
│   │       ├── create_task_usecase.dart
│   │       ├── update_task_usecase.dart
│   │       ├── delete_task_usecase.dart
│   │       ├── get_tasks_usecase.dart
│   │       └── break_down_task_usecase.dart
│   │
│   ├── presentation/                # UI layer
│   │   ├── providers/              # Riverpod providers
│   │   │   ├── task_providers.dart
│   │   │   ├── category_providers.dart
│   │   │   └── theme_providers.dart
│   │   ├── screens/
│   │   │   ├── splash/
│   │   │   │   └── splash_screen.dart
│   │   │   ├── home/
│   │   │   │   ├── home_screen.dart
│   │   │   │   └── widgets/
│   │   │   ├── tasks/
│   │   │   │   ├── task_list_screen.dart
│   │   │   │   ├── task_detail_screen.dart
│   │   │   │   └── widgets/
│   │   │   ├── add_task/
│   │   │   │   ├── add_task_screen.dart
│   │   │   │   ├── task_breakdown_screen.dart
│   │   │   │   └── widgets/
│   │   │   └── settings/
│   │   │       ├── settings_screen.dart
│   │   │       └── widgets/
│   │   ├── widgets/                # Shared widgets
│   │   │   ├── common/
│   │   │   │   ├── loading_indicator.dart
│   │   │   │   ├── error_view.dart
│   │   │   │   ├── empty_view.dart
│   │   │   │   └── primary_button.dart
│   │   │   ├── task/
│   │   │   │   ├── task_card.dart
│   │   │   │   ├── task_form.dart
│   │   │   │   └── progress_ring.dart
│   │   │   └── animations/
│   │   │       └── completion_animation.dart
│   │   └── router/
│   │       └── app_router.dart
│   │
│   └── di/                          # Dependency injection
│       └── injection.dart          # GetIt service locator
│
├── test/
│   ├── unit/                        # Unit tests
│   │   ├── domain/
│   │   │   └── usecases/
│   │   └── data/
│   │       └── repositories/
│   ├── widget/                      # Widget tests
│   │   ├── screens/
│   │   └── widgets/
│   └── helpers/
│       ├── mock_providers.dart
│       └── test_wrapper.dart
│
└── pubspec.yaml
```

---

## 2. 상태 관리 (State Management)

### 선택: **Riverpod 2.x**

**선택 이유:**
1. **학습 곡선 낮음** - Flutter/Dart生态系에서 가장 접근성 good
2. **테스트 용이** - DI가 내장되어 mock하기非常简单
3. **성능 우수** - 불필요한 rebuild 최소화 (select)
4. **컴포넌트화** - 작은 provider로 재사용성
5. **Flutter team 인정** - Google의 권장 상태 관리

### Provider 구조

```dart
// Providers hierarchy
// 1. Repository Providers (원본 데이터)
final taskRepositoryProvider = Provider<ITaskRepository>((ref) => ...);
final categoryRepositoryProvider = Provider<ICategoryRepository>((ref) => ...);

// 2. UseCase Providers (비즈니스 로직)
final createTaskUseCaseProvider = Provider<CreateTaskUseCase>((ref) => ...);
final getTasksUseCaseProvider = Provider<GetTasksUseCase>((ref) => ...);

// 3. State Providers (단순 상태)
final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

// 4. Async Providers (비동기 상태)
final tasksProvider = FutureProvider<List<Task>>((ref) => ...);
final todayTasksProvider = StreamProvider<List<Task>>((ref) => ...);

// 5. StateNotifier Providers (복잡한 상태)
final taskListNotifierProvider = StateNotifierProvider<TaskListNotifier, TaskListState>((ref) => ...);
```

---

## 3. 의존성 주입 (DI Structure)

### 선택: **GetIt + Riverpod**

```dart
// lib/di/injection.dart

import 'package:get_it/get_it.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/datasources/local/hive_database.dart';
import '../data/datasources/local/task_local_datasource.dart';
import '../data/repositories/task_repository.dart';
import '../domain/repositories/i_task_repository.dart';
import '../domain/usecases/create_task_usecase.dart';
import '../domain/usecases/get_tasks_usecase.dart';
import '../presentation/providers/task_providers.dart';

final getIt = GetIt.instance;

Future<void> initDependencies() async {
  // External
  await Hive.initFlutter();
  getIt.registerLazySingleton<HiveDatabase>(() => HiveDatabase());
  
  // Data Sources
  getIt.registerLazySingleton<TaskLocalDatasource>(
    () => TaskLocalDatasource(getIt<HiveDatabase>()),
  );
  
  // Repositories
  getIt.registerLazySingleton<ITaskRepository>(
    () => TaskRepository(getIt<TaskLocalDatasource>()),
  );
  
  // Use Cases
  getIt.registerFactory<CreateTaskUseCase>(
    () => CreateTaskUseCase(getIt<ITaskRepository>()),
  );
  getIt.registerFactory<GetTasksUseCase>(
    () => GetTasksUseCase(getIt<ITaskRepository>()),
  );
  // ... other use cases
}

// Riverpod overrides for testing
ProviderContainer createTestContainer() {
  return ProviderContainer(
    overrides: [
      taskRepositoryProvider.overrideWithValue(MockTaskRepository()),
    ],
  );
}
```

---

## 4. 데이터 흐름 (Data Flow)

### Clean Architecture Layers

```
┌─────────────────────────────────────────────────────────┐
│                    PRESENTATION                          │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐  │
│  │   Screens   │  │   Widgets   │  │   Providers     │  │
│  │  (Widget)   │  │  (Stateless)│  │ (StateNotifier)│  │
│  └──────┬──────┘  └──────┬──────┘  └───────┬────────┘  │
└─────────┼────────────────┼────────────────┼────────────┘
          │                │                │
          ▼                ▼                ▼
┌─────────────────────────────────────────────────────────┐
│                      DOMAIN                              │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐  │
│  │   Entities   │  │  Use Cases   │  │   Interfaces    │  │
│  │   (Pure)     │  │  (Business)  │  │ (Abstractions) │  │
│  └──────┬──────┘  └──────┬──────┘  └───────┬────────┘  │
└─────────┼────────────────┼────────────────┼────────────┘
          │                │                │
          ▼                ▼                ▼
┌─────────────────────────────────────────────────────────┐
│                       DATA                               │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐  │
│  │   Models     │  │ Repositories │  │  Data Sources   │  │
│  │ (JSON/Local) │  │ (Implemen-   │  │   (Hive/Files)  │  │
│  │              │  │  tation)     │  │                 │  │
│  └─────────────┘  └─────────────┘  └─────────────────┘  │
└─────────────────────────────────────────────────────────┘
```

### 데이터流向

```
User Action → Provider.method() → UseCase.execute() 
  → Repository.method() → DataSource.read/write() 
  → Provider.state update → UI rebuild
```

---

## 5. 테스트 전략 (Test Strategy)

### 테스트 피라미드

```
           ┌─────────────┐
           │ Integration │  ~10%
           │   Tests     │
          ┌──────────────┐
          │   Widget    │  ~30%
          │   Tests     │
         ┌───────────────┐
         │    Unit      │  ~60%
         │   Tests      │
```

### 테스트分层

| Layer | Test Type | Coverage Target | Tools |
|-------|-----------|-----------------|-------|
| **Domain** | Unit Test | 80%+ | flutter_test, mocktail |
| **Data** | Unit Test | 70%+ | flutter_test, mocktail |
| **Presentation** | Widget Test | 50%+ | flutter_test, mocktail |
| **Full Flow** | Integration | Critical paths | flutter_test |

### 테스트 예시

```dart
// Unit Test Example
group('CreateTaskUseCase', () {
  late CreateTaskUseCase useCase;
  late MockTaskRepository mockRepository;

  setUp(() {
    mockRepository = MockTaskRepository();
    useCase = CreateTaskUseCase(mockRepository);
  });

  test('should create task successfully', () async {
    // Arrange
    final task = Task(title: 'Test Task', dueDate: DateTime.now());
    when(() => mockRepository.createTask(task)).thenAnswer((_) async => task);

    // Act
    final result = await useCase.execute(task);

    // Assert
    expect(result.title, 'Test Task');
    verify(() => mockRepository.createTask(task)).called(1);
  });
});

// Widget Test Example
group('TaskCard Widget', () {
  testWidgets('should display task title', (tester) async {
    await tester.pumpWidget(
      TestWrapper(
        child: TaskCard(task: Task(title: 'Test Task')),
      ),
    );

    expect(find.text('Test Task'), findsOneWidget);
  });
});
```

---

## 6. 네이밍 컨벤션

### 파일명

| Type | Convention | Example |
|------|------------|---------|
| Model | `{name}_model.dart` | `task_model.dart` |
| Entity | `{name}.dart` | `task.dart` |
| Repository | `{name}_repository.dart` | `task_repository.dart` |
| UseCase | `{action}_{name}_usecase.dart` | `create_task_usecase.dart` |
| Screen | `{name}_screen.dart` | `home_screen.dart` |
| Widget | `{name}.dart` | `task_card.dart` |
| Provider | `{name}_providers.dart` | `task_providers.dart` |
| Theme | `app_theme.dart` | `app_theme.dart` |

### 클래스명

| Type | Suffix | Example |
|------|--------|---------|
| Model | `Model` | `TaskModel` |
| Entity | (none) | `Task` |
| Repository | `Repository` | `TaskRepository` |
| Interface | `I{Name}Repository` | `ITaskRepository` |
| UseCase | `UseCase` | `CreateTaskUseCase` |
| Provider | `Provider/Notifier` | `TaskListNotifier` |
| Screen | `Screen` | `HomeScreen` |
| Widget | (none) | `TaskCard` |

---

## 7. git 커밋 메시지 컨벤션

```
type(scope): subject

[optional body]

[optional footer]
```

### Types
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation
- `style`: Formatting
- `refactor`: Code restructuring
- `test`: Adding tests
- `chore`: Maintenance

### Example
```
feat(task): add task breakdown functionality

- Add WBS (Work Breakdown Structure) feature
- Implement subtask auto-generation
- Add progress calculation logic

Closes #12
```

---

## 8. CI/CD Pipeline (Phase 2)

```yaml
# .github/workflows/test.yaml
name: Test & Analyze

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test --coverage
```

---

## 9. 성능 최적화 지침

1. **const constructors** - 가능한 곳은 항상 사용
2. **RepaintBoundary** -频繁更新 위젯 분리
3. **ListView.builder** -대용량 리스트는 builder 패턴
4. **Image.asset** - 적절한 크기 이미지 사용
5. **Provider.select** - 필요한 state만 listen

---

*문서 작성일: 2026-02-22*
*버전: 1.0.0*
