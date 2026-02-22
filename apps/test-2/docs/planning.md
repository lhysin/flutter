# HabitFlow - Product Planning Document

## 1. Project Overview
**HabitFlow** is a minimalist yet powerful habit formation app designed to help users build consistent routines through "stacking" micro-habits. Unlike simple checklist apps, HabitFlow focuses on the *flow* of a routine—guiding users step-by-step through morning, afternoon, and evening rituals with integrated timers and visual progress.

### Core Philosophy
- **Atomic Habits**: Small, easy wins build momentum.
- **Visual Flow**: Routines are journeys, not just lists.
- **Privacy First**: Local-first architecture with optional sync.

## 2. Target Audience
- **Primary**: Professionals and students (ages 20-40) who struggle with maintaining consistency or feeling overwhelmed by complex productivity tools.
- **Secondary**: People interested in self-improvement, mindfulness, and bio-hacking.
- **Pain Points**:
  - "I start a habit but quit after 3 days."
  - "My to-do list is overwhelming."
  - "I forget to do things at the right time."

## 3. Competitor Analysis

| Feature | **Fabulous** | **Habitica** | **Streaks** | **HabitFlow (Us)** |
| :--- | :--- | :--- | :--- | :--- |
| **Core Concept** | Journey/Coaching | RPG Gamification | Minimalist Tracking | **Routine Stacking & Flow** |
| **UI Style** | Rich, Illustrative | Pixel Art, Retro | High Contrast, Icon-based | **Clean, Modern, Motion-rich** |
| **Complexity** | High (many features) | High (stats, gear) | Low (very simple) | **Medium (focused depth)** |
| **Monetization** | Subscription | Sub + IAP | Paid Upfront | **Freemium (Pro Features)** |

### Differentiation Points
1.  **Routine Mode**: A dedicated "Do It Now" mode that guides you through a routine step-by-step with a focus timer (e.g., "Drink Water (1min)" -> "Stretch (5min)" -> "Read (10min)").
2.  **Haptic & Motion Feedback**: Creating a tactile sense of completion.
3.  **Clean Architecture**: Built as an open-source reference for production-grade Flutter code (TDD, Riverpod, Clean Architecture).

## 4. Feature Specification

### Phase 1: MVP (Minimum Viable Product)
- **Habit Management**: Create, Edit, Delete habits.
- **Routine Builder**: Group habits into routines (Morning, Evening).
- **Daily View**: Timeline of today's tasks.
- **Execution Mode**: Full-screen step-by-step guide for running a routine.
- **Basic Stats**: Streak counter, completion rate.
- **Local Data**: SQLite (Drift) or Hive implementation.

### Phase 2: Expansion (Post-MVP)
- **Advanced Analytics**: Heatmaps, trend lines.
- **Cloud Sync**: Multi-device support.
- **Social**: Share streaks/templates.
- **Gamification**: Badges and levels.
- **Widgets**: Home screen interaction.

## 5. Success Metrics (KPIs)
- **User Retention**: Day-7 and Day-30 retention rates.
- **Routine Completion Rate**: % of started routines that are finished.
- **App Performance**: Cold start < 1s, 60fps consistent UI.
- **Code Quality**: 90%+ Test Coverage, 0 Lint Warnings.
