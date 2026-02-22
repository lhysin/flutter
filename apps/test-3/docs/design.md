# Ralph - UX/UI Design Document

## 1. 정보 구조 (IA - Information Architecture)

### Screen Hierarchy

```
App Root
├── Splash Screen (초기 로딩)
├── Auth (if needed - Phase 2)
└── Main Navigator
    ├── Home (대시보드)
    │   ├── Today's Tasks
    │   ├── Progress Overview
    │   └── Quick Add Button
    ├── Tasks (태스크 목록)
    │   ├── All Tasks
    │   ├── By Category
    │   └── By Status (Active/Completed)
    ├── Add Task (태스크 추가/편집)
    │   ├── Basic Info Form
    │   ├── Task Breakdown (WBS)
    │   └── Preview
    └── Settings (설정)
        ├── Theme
        ├── Notifications
        └── About
```

### Navigation Structure
- **Bottom Navigation Bar** (4 tabs)
  1. Home (대시보드) - `Icons.home_rounded`
  2. Tasks (목록) - `Icons.checklist_rounded`
  3. Add (추가) - `Icons.add_circle_rounded` (Primary FAB-style)
  4. Settings (설정) - `Icons.settings_rounded`

---

## 2. Screen 목록

| Screen | Purpose | Route |
|--------|---------|-------|
| SplashScreen | 앱 초기화, 로고 표시 | `/` |
| HomeScreen | 대시보드, 오늘의 할 일, 진행률 | `/home` |
| TaskListScreen | 전체/카테고리별 태스크 목록 | `/tasks` |
| TaskDetailScreen | 개별 태스크 상세 정보 | `/tasks/:id` |
| AddTaskScreen | 태스크 생성/편집 | `/add` or `/edit/:id` |
| TaskBreakdownScreen | 하위 태스크 분해 (WBS) | `/add/breakdown` |
| SettingsScreen | 앱 설정 | `/settings` |

---

## 3. 화면별 상태 (States)

### 3.1 HomeScreen (대시보드)

| State | Condition | UI Display |
|-------|-----------|-------------|
| **Normal** | 데이터 있음 | Today's tasks + Progress ring |
| **Loading** | 데이터 fetching 중 | Skeleton loader ( shimmer) |
| **Empty** | 오늘 할 일 없음 | Empty illustration + "오늘 할 일 추가" CTA |
| **Error** | 데이터 로드 실패 | Error card + "다시 시도" 버튼 |

### 3.2 TaskListScreen

| State | Condition | UI Display |
|-------|-----------|-------------|
| **Normal** | 목록 있음 | ListView with TaskCard |
| **Loading** | 로딩 중 | Skeleton cards (3개) |
| **Empty** | 태스크 없음 | Empty illustration + "첫 태스크 추가" CTA |
| **Error** | 로드 실패 | Error banner + "재시도" |

### 3.3 AddTaskScreen

| State | Condition | UI Display |
|-------|-----------|-------------|
| **Normal** | 입력 중 | Form fields |
| **Loading** | 저장 중 | Full screen loader overlay |
| **Error** | 저장 실패 | SnackBar error message |
| **Success** | 저장 성공 | Navigate back + SnackBar success |

### 3.4 TaskDetailScreen

| State | Condition | UI Display |
|-------|-----------|-------------|
| **Normal** | 데이터 있음 | Full task details + Subtasks |
| **Loading** | 로딩 중 | Skeleton loader |
| **NotFound** | 태스크 없음 | 404 illustration + "뒤로 가기" |

---

## 4. 디자인 시스템

### 4.1 Color Palette

```dart
// Primary Colors
const Color primary = Color(0xFF6C63FF);      // 보라색 (Ralph Brand)
const Color primaryLight = Color(0xFF9D97FF);
const Color primaryDark = Color(0xFF4A42D9);

// Secondary Colors
const Color secondary = Color(0xFFFF6B6B);     // 코랄 (Achieved/Celebration)
const Color secondaryLight = Color(0xFFFF9B9B);
const Color secondaryDark = Color(0xFFE64545);

// Neutral Colors
const Color background = Color(0xFFF8F9FA);    // 밝은 회색
const Color surface = Color(0xFFFFFFFF);       // 흰색
const Color surfaceVariant = Color(0xFFF1F3F5);
const Color onSurface = Color(0xFF1A1A2E);    // 거의 검정
const Color onSurfaceVariant = Color(0xFF6C757D);
const Color divider = Color(0xFFE9ECEF);

// Semantic Colors
const Color success = Color(0xFF28A745);        // 완료/성공
const Color warning = Color(0xFFFFC107);       // 경고/우선순위 높음
const Color error = Color(0xFFDC3545);         // 에러
const Color info = Color(0xFF17A2B8);          // 정보

// Priority Colors
const Color priorityHigh = Color(0xFFFF6B6B);  // 높음 - 코랄
const Color priorityMedium = Color(0xFFFFC107); // 중간 - 노랑
const Color priorityLow = Color(0xFF28A745);    // 낮음 - 초록

// Dark Mode Colors
const Color darkBackground = Color(0xFF121212);
const Color darkSurface = Color(0xFF1E1E1E);
const Color darkSurfaceVariant = Color(0xFF2D2D2D);
const Color darkOnSurface = Color(0xFFE9ECEF);
```

### 4.2 Typography

```dart
// Font Family: Pretendard (한국어 최적화) - Fallback: system default

// Heading Styles
headlineLarge: TextStyle(
  fontSize: 32,
  fontWeight: FontWeight.w700,
  height: 1.25,
  letterSpacing: -0.5,
); // "오늘의 진행률"

headlineMedium: TextStyle(
  fontSize: 24,
  fontWeight: FontWeight.w600,
  height: 1.33,
  letterSpacing: -0.25,
); // Screen titles

headlineSmall: TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.w600,
  height: 1.4,
); // Section headers

// Body Styles
bodyLarge: TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w400,
  height: 1.5,
); // Primary content

bodyMedium: TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w400,
  height: 1.43,
); // Secondary content

bodySmall: TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w400,
  height: 1.33,
); // Caption, metadata

// Label Styles
labelLarge: TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w500,
  height: 1.43,
  letterSpacing: 0.1,
); // Button text

labelMedium: TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w500,
  height: 1.33,
); // Chip, small label

labelSmall: TextStyle(
  fontSize: 10,
  fontWeight: FontWeight.w500,
  height: 1.4,
); // Tiny labels
```

### 4.3 Component Rules

#### TaskCard
- Height: auto (min 72px)
- Padding: 16px
- Border Radius: 12px
- Shadow: `elevation: 2` (light mode)
- States: Default, Pressed (scale 0.98), Completed (strikethrough + opacity 0.6)

#### PrimaryButton
- Height: 48px
- Border Radius: 12px
- Background: primary
- Text: white, labelLarge
- Pressed: primaryDark

#### TextInput
- Height: 56px
- Border Radius: 12px
- Border: 1px solid divider (default), 2px solid primary (focused)
- Error: 2px solid error

#### ProgressRing
- Size: 120px (large), 64px (small)
- Stroke Width: 8px (large), 4px (small)
- Background: surfaceVariant
- Progress: primary gradient

#### BottomNavBar
- Height: 64px + safe area
- Background: surface
- Selected: primary
- Unselected: onSurfaceVariant

#### FloatingActionButton
- Size: 56px
- Background: primary
- Icon: white
- Shadow: elevation 6

---

## 5. 반응형 설계 (Responsive Design)

### Breakpoints

| Device | Width | Layout Adaptation |
|--------|-------|-------------------|
| Mobile (Compact) | < 600px | Single column, full width cards |
| Tablet (Medium) | 600-840px | Two column grid where appropriate |
| Desktop (Expanded) | > 840px | Max content width 600px centered |

### Adaptive Widgets

- `LayoutBuilder` - Breakpoint별 다른 레이아웃
- `FractionallySizedBox` - 화면 비율 기반 크기
- `SafeArea` - 노치/바 영역 보호
- `MediaQuery` - 플랫폼별 최적화

---

## 6. UX 흐름 (User Flows)

### 6.1 태스크 생성 → 분해 → 완료 플로우

```
[Home] → [+버튼] → [AddTaskScreen]
  ↓
제목 입력: "운동 하기"
  ↓
[분해 제안] 버튼 탭 → [TaskBreakdownScreen]
  ↓
자동 제안: ["운동mat 풀기", "유튜브教程 열기", "5분 운동하기"]
  ↓
사용자 편집/확인 → [저장]
  ↓
[Home]에 새 태스크 표시 (진행률 0%)
  ↓
사용자 하위 태스크 완료 체크
  ↓
진행률 33% → 66% → 100%
  ↓
마지막 하위 태스크 완료 → [완료 애니메이션] 🎉
  ↓
점수 +10, 축하 메시지
```

### 6.2 일일 리뷰 플로우

```
[Home] → 자정 or 수동 트리거
  ↓
"오늘를回顾해보세요" 화면
  ↓
완료한 태스크 목록 표시
  ↓
"내일 할 일" 선택/추가
  ↓
[저장] → 다음 날 새 출발
```

---

## 7. 애니메이션 정의

| Animation | Duration | Curve | Description |
|-----------|----------|-------|-------------|
| Page Transition | 300ms | easeInOut | 기본 화면 전환 |
| Card Press | 100ms | easeOut | 카드 클릭 시 스케일 |
| Progress Update | 500ms | easeInOutC | 진행률 증가 애니메이션 |
| Completion Celebration | 1500ms | bounceOut | 완료 시 코니페티+(Confetti) |
| FAB Press | 150ms | easeIn | 플로팅 버튼 터치 |
| List Item Add | 300ms | easeOut | 리스트에 새 항목 추가 |
| Skeleton Shimmer | 1500ms | linear | 로딩 스kelton 움직임 |

---

## 8. 접근성 (Accessibility)

- **Contrast Ratio**: 최소 4.5:1 (WCAG AA)
- **Touch Target**: 최소 48x48px
- **Screen Reader**: 모든 컴포넌트 semantic labels
- **Text Scaling**: 시스템 글꼴 크기 지원
- **Reduced Motion**: 설정 시 애니메이션 비활성화

---

## 9. 로컬라이제이션

### 지원 언어
1. **한국어 (ko)** - Primary
2. 영어 (en) - Secondary

### 날짜/시간 형식
- 한국어: "2026년 2월 22일 (일)", "오후 3:30"
- 영어: "Feb 22, 2026", "3:30 PM"

---

*문서 작성일: 2026-02-22*
*버전: 1.0.0*
