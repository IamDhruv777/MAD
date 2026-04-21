import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/workouts/data/datasources/workout_remote_datasource.dart';
import '../../features/workouts/data/repositories/demo_workout_repository_impl.dart';
import '../../features/workouts/data/repositories/workout_repository_impl.dart';
import '../../features/workouts/presentation/providers/workout_provider.dart';
import '../../features/water_tracker/data/datasources/water_remote_datasource.dart';
import '../../features/water_tracker/data/repositories/demo_water_repository_impl.dart';
import '../../features/water_tracker/data/repositories/water_repository_impl.dart';
import '../../features/water_tracker/presentation/providers/water_provider.dart';
import '../../features/diet/data/repositories/demo_diet_repository_impl.dart';
import '../../features/diet/data/repositories/diet_repository.dart';
import '../../features/diet/presentation/providers/diet_provider.dart';

final sl = GetIt.instance; // sl is short for service locator

Future<void> init() async {
  // External
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);

  // Core (Network, local storage, etc - empty for now)

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      firebaseAuth: sl(),
      firestore: sl(),
    ),
  );
  sl.registerLazySingleton<WorkoutRemoteDataSource>(
    () => WorkoutRemoteDataSourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<WaterRemoteDataSource>(
    () => WaterRemoteDataSourceImpl(firestore: sl()),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<WorkoutRepositoryImpl>(
    () => WorkoutRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<DemoWorkoutRepositoryImpl>(
    () => DemoWorkoutRepositoryImpl(),
  );
  sl.registerLazySingleton<WaterRepositoryImpl>(
    () => WaterRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<DemoWaterRepositoryImpl>(
    () => DemoWaterRepositoryImpl(),
  );

  // --- Diet ---
  sl.registerLazySingleton<DietRepository>(
    () => DietRepository(firestore: sl()),
  );
  sl.registerLazySingleton<DemoDietRepositoryImpl>(
    () => DemoDietRepositoryImpl(),
  );

  // Providers / ViewModels
  sl.registerFactory(() => AuthProvider(authRepository: sl()));
  sl.registerFactory(() => WorkoutProvider(
        firestoreRepository: sl<WorkoutRepositoryImpl>(),
        demoRepository: sl<DemoWorkoutRepositoryImpl>(),
        authProvider: sl(),
      ));
  sl.registerFactory(() => WaterProvider(
        firestoreRepository: sl<WaterRepositoryImpl>(),
        demoRepository: sl<DemoWaterRepositoryImpl>(),
        authProvider: sl(),
      ));
  sl.registerFactory(() => DietProvider(
        demoRepository: sl<DemoDietRepositoryImpl>(),
        firestoreRepository: sl<DietRepository>(),
        authProvider: sl(),
      ));
}
