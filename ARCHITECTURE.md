# Architecture 🏗️

GymPal strictly adheres to **Clean Architecture** patterns to separate concerns, making the app testable and scalable.

## Folder Structure
```
lib/
├── core/
│   ├── errors/          # Failure handling (dartz)
│   ├── network/         # Network info, interceptors
│   ├── theme/           # Colors, dimensions, AppTheme
│   └── utils/           # Validators, formatters
├── features/
│   ├── auth/            # Authentication module
│   │   ├── data/        # Models, Remote/Local DataSources, RepositoryImpl
│   │   ├── domain/      # Entities, Repositories (Interface)
│   │   └── presentation/# Screens, ViewModels/Providers
│   ├── workouts/
│   ├── exercises/
│   ├── logs/
│   ├── progress/
│   ├── profile/
│   ├── goals/
│   ├── water_tracker/
│   └── journal/
├── shared/
│   ├── widgets/         # Reusable UI components
│   └── mock_data/       # Fallback data
└── main.dart
```

## Layers

### Domain Layer (Inner Core)
- Completely independent of other layers.
- **Entities**: Plain objects containing business logic.
- **Repositories**: Abstract classes defining the contract for data operations.

### Data Layer
- Implements the Domain Repositories.
- **Models**: Extensions of Entities with `fromJson` / `toJson` capabilities.
- **RemoteDataSource**: Interacts with Firebase Firestore.
- **LocalDataSource**: Interacts with local storage (SharedPreferences / Hive).
- **RepositoryImpl**: Handles data mapping and error catching, returning `Either<Failure, Success>` using `dartz`.

### Presentation Layer
- **Screens**: Flutter UI widgets.
- **Providers**: State management handling business logic bridging the UI and Domain layer.
