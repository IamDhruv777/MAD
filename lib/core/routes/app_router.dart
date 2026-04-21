import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Auth screens
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/landing_screen.dart';

// Profile screens
import '../../features/profile/presentation/screens/setup_profile_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';

// Main feature screens
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/workouts/presentation/screens/workout_list_screen.dart';
import '../../features/workouts/presentation/screens/workout_detail_screen.dart';
import '../../features/workouts/presentation/screens/workout_create_screen.dart';
import '../../features/exercises/presentation/screens/exercise_list_screen.dart';
import '../../features/exercises/presentation/screens/exercise_detail_screen.dart';
import '../../features/logs/presentation/screens/active_workout_screen.dart';
import '../../features/logs/presentation/screens/workout_complete_screen.dart';
import '../../features/progress/presentation/screens/progress_dashboard_screen.dart';
import '../../features/goals/presentation/screens/goals_screen.dart';
import '../../features/journal/presentation/screens/journal_screen.dart';
import '../../features/water_tracker/presentation/screens/water_tracker_screen.dart';
import '../../features/schedule/presentation/screens/schedule_screen.dart';
import '../../features/diet/presentation/screens/diet_dashboard_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // Only redirect from root - let splash screen handle auth logic
      return null;
    },
    routes: [
      // --- Splash & Auth ---
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/landing',
        builder: (context, state) => const LandingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // --- Profile Setup ---
      GoRoute(
        path: '/setup-profile',
        builder: (context, state) => const SetupProfileScreen(),
      ),

      // --- Main App ---
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),

      // --- Workouts ---
      GoRoute(
        path: '/workouts',
        builder: (context, state) => const WorkoutListScreen(),
        routes: [
          GoRoute(
            path: 'create',
            builder: (context, state) => const WorkoutCreateScreen(),
          ),
          GoRoute(
            path: ':workoutId',
            builder: (context, state) {
              final workoutId = state.pathParameters['workoutId']!;
              return WorkoutDetailScreen(workoutId: workoutId);
            },
          ),
        ],
      ),

      // --- Exercises ---
      GoRoute(
        path: '/exercises',
        builder: (context, state) => const ExerciseListScreen(),
        routes: [
          GoRoute(
            path: ':exerciseId',
            builder: (context, state) {
              final exerciseId = state.pathParameters['exerciseId']!;
              return ExerciseDetailScreen(exerciseId: exerciseId);
            },
          ),
        ],
      ),

      // --- Workout Logging ---
      GoRoute(
        path: '/active-workout',
        builder: (context, state) {
          final workoutId = state.uri.queryParameters['workoutId'] ?? '';
          return ActiveWorkoutScreen(workoutId: workoutId);
        },
      ),
      GoRoute(
        path: '/workout-complete',
        builder: (context, state) {
          final workoutId = state.uri.queryParameters['workoutId'] ?? '';
          return WorkoutCompleteScreen(workoutId: workoutId);
        },
      ),

      // --- Other Features ---
      GoRoute(
        path: '/progress',
        builder: (context, state) => const ProgressDashboardScreen(),
      ),
      GoRoute(
        path: '/schedule',
        builder: (context, state) => const ScheduleScreen(),
      ),
      GoRoute(
        path: '/goals',
        builder: (context, state) => const GoalsScreen(),
      ),
      GoRoute(
        path: '/journal',
        builder: (context, state) => const JournalScreen(),
      ),
      GoRoute(
        path: '/water-tracker',
        builder: (context, state) => const WaterTrackerScreen(),
      ),
      GoRoute(
        path: '/diet',
        builder: (context, state) => const DietDashboardScreen(),
      ),
    ],
  );
}
