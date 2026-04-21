import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';

class WorkoutCompleteScreen extends StatelessWidget {
  final String workoutId;
  const WorkoutCompleteScreen({super.key, required this.workoutId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Icon(
                Icons.emoji_events,
                size: 120,
                color: Colors.amber,
              ),
              const SizedBox(height: 20),
              Text(
                'Workout Complete!',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Great job crushing that session. You\'re one step closer to your goals.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatItem(context, 'Volume', '4500 kg', Icons.fitness_center),
                  _buildStatItem(context, 'Time', '45 min', Icons.timer),
                  _buildStatItem(context, 'PRs', '2', Icons.workspace_premium),
                ],
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  // Pop back to home
                  context.go('/dashboard');
                },
                child: const Text('Back to Home'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String title, String val, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 30),
        const SizedBox(height: 10),
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        Text(title, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
