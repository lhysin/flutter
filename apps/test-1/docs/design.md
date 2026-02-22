# FocusFlow UX/UI Design

## 1. Information Architecture (IA)
- Home
  - Daily summary
  - Task list
  - Quick add
  - Filter tabs
- Focus Session (next iterations)
  - Task binding
  - Timer control
  - Session completion feedback
- Insights (next iterations)
  - Daily/weekly completion trends

## 2. Screen Inventory
- **HomeScreen**: primary execution surface for task capture and completion.
- **AddTaskDialog**: quick text input with validation and submit.
- **ErrorView**: retry CTA for repository/service failures.
- **EmptyView**: guidance state with friendly onboarding nudge.

## 3. UI States by Screen

### HomeScreen
- **Normal**: summary cards + filter chips + task list.
- **Loading**: top-level progress indicator and disabled interactions.
- **Error**: error message + retry button.
- **Empty**: no tasks illustration text + add button.

### AddTaskDialog
- **Normal**: text field + cancel/add actions.
- **Validation Error**: inline helper text for empty/whitespace values.

## 4. Design System

### Color Tokens
- `canvas`: `#F4F6F8`
- `surface`: `#FFFFFF`
- `surfaceAlt`: `#E9EEF2`
- `primary`: `#1D6FA5`
- `accent`: `#2A9D8F`
- `warning`: `#DD6B20`
- `error`: `#C53030`
- `textStrong`: `#1F2933`
- `textMuted`: `#52606D`

### Typography
- Primary family: `Noto Sans` (fallback to system sans)
- Display: 28/700
- Headline: 22/700
- Title: 18/600
- Body: 15/400
- Label: 13/500

### Component Rules
- Cards use 16 radius with subtle border instead of heavy shadows.
- Buttons maintain minimum height 44 for touch accessibility.
- Chips use clear selected/unselected contrast and semantic labels.
- Input fields always show clear focus ring and validation state.

## 5. Responsive Behavior
- **Phone (<600dp)**: single column, fixed bottom action button.
- **Tablet (>=600dp)**: centered content max width 720dp with split summary/task sections.
- Horizontal padding scales from 16dp (phone) to 28dp (tablet).

## 6. UX Flows

### Flow A: Add and Complete Task
1. User opens HomeScreen.
2. User taps add button.
3. User enters task title and confirms.
4. Task appears at top of active list.
5. User taps checkbox to mark complete.
6. Summary updates immediately.

### Flow B: Recovery from Failure
1. Repository emits load failure.
2. User sees explicit error state and retry CTA.
3. User taps retry.
4. Screen returns to loading then normal/empty state.

## 7. Iteration-1 UX Quality Checklist
- All mandatory states exist and are testable.
- Empty and error messages are specific and actionable.
- Interaction latency target: sub-100ms UI response for task toggle/add.
- No visual dependence on default Material seed purple style.
