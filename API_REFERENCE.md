# API Reference 📡

GymPal uses Firebase Firestore as its backend. There is no traditional REST API, but rather direct communication with Firestore via the domain-driven repository pattern.

## Services Overview

### `AuthService`
- `signInWithEmail(String email, String password)`
- `signUp(String email, String password, String name)`
- `signOut()`
- `resetPassword(String email)`

### `UserProfileService`
- `getProfile(String uid)`: Returns `ProfileEntity`
- `updateProfile(ProfileEntity profile)`

### `ExerciseService`
- `getExercises(String? muscleGroup, String? query)`: Returns `List<ExerciseEntity>`
- `getExerciseById(String id)`

### `WorkoutService`
- `getUserWorkouts(String uid)`
- `createWorkout(WorkoutEntity workout)`
- `updateWorkout(WorkoutEntity workout)`
- `deleteWorkout(String id)`

### `WorkoutLogService`
- `logWorkout(WorkoutLogEntity log)`
- `getLogs(String uid, DateTime start, DateTime end)`

### `ProgressDashboard & WaterTracker`
Use specific remote datasources that pull daily/weekly stats. Hydration is stored in a `water_logs` collection.
