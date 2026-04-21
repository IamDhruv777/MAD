import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_colors.dart';

class WorkoutDetailScreen extends StatelessWidget {
  final String workoutId;
  const WorkoutDetailScreen({super.key, required this.workoutId});

  @override
  Widget build(BuildContext context) {
    int workoutIndex = 0;
    if (workoutId.contains('_')) {
      workoutIndex = int.tryParse(workoutId.split('_').first) ?? 0;
    }
    
    List<String> _exerciseNames;
    String _workoutName;
    String _workoutDesc;
    switch (workoutIndex) {
      case 0:
        _workoutName = 'Push Day (Chest + Triceps)';
        _workoutDesc = 'Focusing on chest, triceps and shoulders. Takes about 45 minutes.';
        _exerciseNames = ['Bench Press', 'Incline DB Press', 'Overhead Press', 'Lateral Raises', 'Tricep Pushdown', 'Overhead Extension'];
        break;
      case 1:
        _workoutName = 'Pull Day (Back + Biceps)';
        _workoutDesc = 'Focusing on back, rear delts and biceps. Takes about 50 minutes.';
        _exerciseNames = ['Deadlift', 'Barbell Row', 'Pull-ups', 'Lat Pulldown', 'Face Pulls', 'Barbell Curls', 'Hammer Curls'];
        break;
      case 2:
        _workoutName = 'Leg Day';
        _workoutDesc = 'Focusing on quads, hamstrings and glutes. Takes about 60 minutes.';
        _exerciseNames = ['Squat', 'Leg Press', 'Romanian Deadlift', 'Leg Extensions', 'Hamstring Curls', 'Calf Raises', 'Walking Lunges', 'Hip Thrusts'];
        break;
      case 3:
        _workoutName = 'Full Body A';
        _workoutDesc = 'Full body compound movements. Takes about 40 minutes.';
        _exerciseNames = ['Squat', 'Bench Press', 'Barbell Row', 'Overhead Press', 'Pull-ups', 'Lateral Raises'];
        break;
      case 4:
        _workoutName = 'Cardio & Core';
        _workoutDesc = 'Endurance and core strength. Takes about 35 minutes.';
        _exerciseNames = ['Treadmill Sprint', 'Plank', 'Crunches', 'Leg Raises', 'Russian Twists'];
        break;
      default:
        _workoutName = 'Workout';
        _workoutDesc = 'Custom workout routine.';
        _exerciseNames = ['Bench Press', 'Squat', 'Deadlift'];
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Details'),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: () {}),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _workoutName,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 5),
              Text(
                _workoutDesc,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey,
                    ),
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 10),
              Text(
                'Exercises (${_exerciseNames.length})',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _exerciseNames.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(child: Icon(Icons.fitness_center)),
                    ),
                    title: Text(_exerciseNames[index]),
                    subtitle: const Text('3 Sets x 10 Reps'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: ElevatedButton(
            onPressed: () => context.push('/active-workout?workoutId=$workoutId'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Start Workout', style: TextStyle(fontSize: 18)),
          ),
        ),
      ),
    );
  }
}
