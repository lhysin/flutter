# HabitFlow - UX/UI Design Document

## 1. Information Architecture (IA)

### Root Structure (Bottom Navigation)
1.  **Dashboard (Home)**: Focus on *today*. Timeline of routines and habits.
2.  **Routines (Manage)**: Library of all routines (Morning, Evening, Workout).
3.  **Stats (Insights)**: Progress visualization.
4.  **Settings**: Profile, Theme, Notifications, Backup.

## 2. Screen List & Flow

### A. Onboarding
- **Splash Screen**: Logo animation.
- **Intro Slides**: Value proposition (Stack habits, Flow through routines, Track progress).
- **Setup**: "What is your main goal?" (Focus, Health, Mindfulness).
- **Permissions**: Notifications request (contextual).

### B. Dashboard (Home)
- **Header**: Greeting + Current Streak.
- **Timeline View**: Vertical list of routines/habits sorted by time.
  - *State: Empty* -> "Start your journey. Add a routine."
  - *State: Active* -> Highlight current time block.
- **Floating Action Button (FAB)**: Quick add habit.

### C. Execution Mode (The "Flow")
*Crucial Differentiator*
- **Full Screen**: Immersive view. No distractions.
- **Timer**: Circular progress for current habit duration.
- **Controls**: Play/Pause, Skip, Done.
- **Transition**: Smooth animation to next habit in routine.
- **Completion**: Summary screen + Reward animation.

### D. Routine Management
- **List View**: Cards for each routine.
- **Detail/Edit View**:
  - Reorderable list of habits.
  - Time settings (Start time, Duration).
  - Reminder toggle.

### E. Analytics
- **Calendar Heatmap**: GitHub-style activity grid.
- **Charts**: Weekly completion rate (Bar chart).

## 3. Design System

### A. Color Palette
*Theme: "Calm Focus"*
- **Primary**: `Teal 500` (#009688) - Action, Success.
- **Secondary**: `Coral 400` (#FF7043) - Highlights, Energy.
- **Background (Light)**: `Grey 50` (#FAFAFA).
- **Surface (Light)**: `White` (#FFFFFF).
- **Background (Dark)**: `Grey 900` (#121212).
- **Surface (Dark)**: `Grey 800` (#424242).
- **Error**: `Red 400` (#EF5350).

### B. Typography
*Font Family: Inter or Poppins*
- **H1 (Large Title)**: 32sp, Bold.
- **H2 (Section)**: 24sp, Semi-bold.
- **H3 (Card Title)**: 18sp, Medium.
- **Body**: 16sp, Regular.
- **Caption**: 12sp, Grey.

### C. Component Rules
- **Cards**: Rounded corners (16dp), subtle elevation (2dp).
- **Buttons**:
  - Primary: Filled, Full width on forms.
  - Secondary: Outlined.
  - Text: For "Cancel" or less important actions.
- **Inputs**: Outlined text fields with floating labels.

## 4. UX Patterns & States

### Loading States
- **Skeleton Screens**: Use shimmering placeholders instead of spinning loaders for structure.
- **Progressive Loading**: Load visible content first.

### Error States
- **Network**: "Offline mode active" banner (top).
- **Form**: Inline validation errors (red text below field).
- **Critical**: Full screen error with "Retry" button.

### Empty States
- **Dashboard**: Illustration of a person relaxing. "No habits for today."
- **Stats**: "Complete your first routine to see insights."

## 5. Responsive Strategy
- **Mobile**: Single column, bottom nav.
- **Tablet/Desktop**: Split view (Left: Nav/List, Right: Detail/Stats).
- **Foldable**: Adaptive layout for hinge.
