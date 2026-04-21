# GymPal 💪

GymPal is a comprehensive, personalized fitness tracking mobile application built with Flutter and Firebase. It follows Clean Architecture principles to ensure scalability, maintainability, and testability.

## Features
- **Authentication**: Email/password sign up, login, and forgot password.
- **Workout Tracking**: Log exercises, sets, reps, and weights in real-time.
- **Exercise Library**: Browse a rich database of exercises categorized by muscle groups.
- **Progress Tracking**: Visualize your volume over time, personal records, and body measurements.
- **Hydration**: Daily water intake tracking and reminders.
- **Fitness Journal**: Document daily moods, thoughts, and workout notes.
- **Goals**: Set and track numeric fitness goals.

## Architecture
GymPal uses **Clean Architecture** combined with **Provider** for state management.
- `lib/core/`: App-wide configurations, themes, routing, utilities.
- `lib/features/`: Feature-specific modules (Auth, Workouts, Profile, etc.) built with Domain, Data, and Presentation layers.
- `lib/shared/`: Shared UI components and widgets.

## Getting Started
1. Clone the repository.
2. Run `flutter pub get` to install dependencies.
3. Hook up Firebase by running `flutterfire configure`.
4. Run the app: `flutter run`.

## Tech Stack
- Flutter & Dart
- Firebase (Auth, Firestore)
- go_router for declarative routing
- provider for state management
- fl_chart for progress visualization
- dartz for functional error handling
