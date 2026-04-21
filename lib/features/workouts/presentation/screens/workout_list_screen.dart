import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_colors.dart';

import 'package:provider/provider.dart';
import '../../../../features/workouts/presentation/providers/workout_provider.dart';

class WorkoutListScreen extends StatelessWidget {
  const WorkoutListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final workoutProvider = context.watch<WorkoutProvider>();
    final workouts = workoutProvider.workouts;
    final routinesCount = workouts.length;

    int currentWeekSessions = 0;
    int currentWeekDuration = 0;
    final now = DateTime.now();
    for (var w in workouts) {
      if (now.difference(w.createdAt).inDays <= 7) {
        currentWeekSessions++;
        currentWeekDuration += w.estimatedDuration;
      }
    }

    final hoursThisWeek = (currentWeekDuration / 60).toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Workouts', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.search_rounded), onPressed: () {}),
          const SizedBox(width: 8),
        ],
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Quick Stats Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppDimensions.paddingLarge, 0, AppDimensions.paddingLarge, AppDimensions.paddingMedium),
              child: Row(
                children: [
                  _buildMiniStat(context, '$routinesCount', 'Routines', Icons.playlist_play_rounded),
                  const SizedBox(width: AppDimensions.paddingMedium),
                  _buildMiniStat(context, '$currentWeekSessions', 'Sessions', Icons.calendar_today_rounded),
                  const SizedBox(width: AppDimensions.paddingMedium),
                  _buildMiniStat(context, '${hoursThisWeek}h', 'This Week', Icons.timer_rounded),
                ],
              ).animate().fadeIn(duration: 400.ms),
            ),
            // List
            Expanded(
              child: workouts.isEmpty 
               ? const Center(child: Text('No workouts logged yet', style: TextStyle(color: Colors.white54)))
               : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingLarge),
                  physics: const BouncingScrollPhysics(),
                  itemCount: workouts.length,
                  itemBuilder: (context, index) {
                    return _buildWorkoutCard(context, index, workouts)
                        .animate(delay: (index * 60).ms)
                        .fadeIn()
                        .slideY(begin: 0.2, end: 0);
                  },
                ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/workouts/create'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Routine', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildMiniStat(BuildContext context, String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 18),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutCard(BuildContext context, int index, List<dynamic> workouts) {
    final workout = workouts[index];
    final tags = workout.targetMuscles as List<String>;
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text('💪',
                        style: TextStyle(fontSize: 24)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workout.workoutName as String,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${workout.exerciseIds.length} Exercises  •  ~${workout.estimatedDuration} min',
                        style: const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded, color: Colors.grey),
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: tags.map((tag) => _buildTag(tag)).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.push('/workouts/${index}_workout'),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary),
                    ),
                    child: const Text('View Details'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => context.push(
                        '/active-workout?workoutId=${index}_workout'),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start Workout'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Text(text,
          style: const TextStyle(
              color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}
