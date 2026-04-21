import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:confetti/confetti.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../shared/widgets/plate_calculator.dart';
import '../../../../shared/widgets/rest_timer.dart';
import '../../../../shared/widgets/confetti_overlay.dart';
import 'package:provider/provider.dart';
import '../../../workouts/presentation/providers/workout_provider.dart';
import '../../../workouts/data/models/workout_model.dart';
import 'package:uuid/uuid.dart';

// ── Set data model ─────────────────────────────────────────────────────
class _SetData {
  TextEditingController weightCtrl;
  TextEditingController repsCtrl;
  bool isCompleted;

  _SetData({String weight = '60', String reps = '10'})
      : weightCtrl = TextEditingController(text: weight),
        repsCtrl = TextEditingController(text: reps),
        isCompleted = false;

  void dispose() {
    weightCtrl.dispose();
    repsCtrl.dispose();
  }
}

// ── Active Workout Screen ──────────────────────────────────────────────
class ActiveWorkoutScreen extends StatefulWidget {
  final String workoutId;
  const ActiveWorkoutScreen({super.key, required this.workoutId});

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen> {
  int _secondsElapsed = 0;
  Timer? _timer;
  late ConfettiController _confettiCtrl;

  // Each exercise has its own list of sets
  late final List<List<_SetData>> _exerciseSets;
  late final List<String> _exerciseNames;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 2));

    // Parse workoutId which looks like "0_workout"
    int workoutIndex = 0;
    if (widget.workoutId.contains('_')) {
      workoutIndex = int.tryParse(widget.workoutId.split('_').first) ?? 0;
    }
    
    // Dynamically map exercises based on WorkoutListScreen
    switch (workoutIndex) {
      case 0: // Push Day
        _exerciseNames = ['Bench Press', 'Incline DB Press', 'Overhead Press', 'Lateral Raises', 'Tricep Pushdown', 'Overhead Extension'];
        break;
      case 1: // Pull Day
        _exerciseNames = ['Deadlift', 'Barbell Row', 'Pull-ups', 'Lat Pulldown', 'Face Pulls', 'Barbell Curls', 'Hammer Curls'];
        break;
      case 2: // Leg Day
        _exerciseNames = ['Squat', 'Leg Press', 'Romanian Deadlift', 'Leg Extensions', 'Hamstring Curls', 'Calf Raises', 'Walking Lunges', 'Hip Thrusts'];
        break;
      case 3: // Full Body A
        _exerciseNames = ['Squat', 'Bench Press', 'Barbell Row', 'Overhead Press', 'Pull-ups', 'Lateral Raises'];
        break;
      case 4: // Cardio & Core
        _exerciseNames = ['Treadmill Sprint', 'Plank', 'Crunches', 'Leg Raises', 'Russian Twists'];
        break;
      default:
        _exerciseNames = ['Bench Press', 'Squat', 'Deadlift'];
    }
    
    _exerciseSets = List.generate(
      _exerciseNames.length,
      (_) => [_SetData(), _SetData(), _SetData()],
    );

    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() => _secondsElapsed++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _confettiCtrl.dispose();
    for (final sets in _exerciseSets) {
      for (final s in sets) {
        s.dispose();
      }
    }
    super.dispose();
  }

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _finishWorkout() async {
    _timer?.cancel();
    
    // Determine basic workout name from index
    int workoutIndex = 0;
    if (widget.workoutId.contains('_')) {
      workoutIndex = int.tryParse(widget.workoutId.split('_').first) ?? 0;
    }
    
    String wName = 'Custom Workout';
    if (workoutIndex == 0) wName = 'Push Day';
    else if (workoutIndex == 1) wName = 'Pull Day';
    else if (workoutIndex == 2) wName = 'Leg Day';
    else if (workoutIndex == 3) wName = 'Full Body A';
    else if (workoutIndex == 4) wName = 'Cardio & Core';

    final durationMin = (_secondsElapsed / 60).round();
    final newWorkout = WorkoutModel(
      id: const Uuid().v4(),
      userId: '', // Provided by the provider
      workoutName: wName,
      description: 'Completed in ${durationMin}m',
      exerciseIds: _exerciseNames,
      estimatedDuration: durationMin,
      targetMuscles: _exerciseNames.take(2).toList(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // Save to provider
    await context.read<WorkoutProvider>().saveWorkout(newWorkout);

    if (mounted) {
      context.pushReplacement('/workout-complete?workoutId=${widget.workoutId}');
    }
  }

  void _addSet(int exerciseIndex) {
    setState(() => _exerciseSets[exerciseIndex].add(_SetData()));
  }

  void _toggleSet(int exerciseIndex, int setIndex) {
    setState(() {
      final set = _exerciseSets[exerciseIndex][setIndex];
      set.isCompleted = !set.isCompleted;
      
      if (set.isCompleted) {
        final w = double.tryParse(set.weightCtrl.text) ?? 0;
        // Mock PR trigger: Any weight >= 100kg triggers confetti!
        if (w >= 100) {
          _confettiCtrl.play();
        } else {
          // Normal set: show rest timer
          showRestTimer(context);
        }
      }
    });
  }

  int get _intensityScore {
    double totalVolume = 0;
    for (final sets in _exerciseSets) {
      for (final s in sets) {
        if (s.isCompleted) {
          final w = double.tryParse(s.weightCtrl.text) ?? 0;
          final r = double.tryParse(s.repsCtrl.text) ?? 0;
          totalVolume += (w * r);
        }
      }
    }
    // Scale it so 5000 volume = 100 score
    return (totalVolume / 50).clamp(0, 100).toInt();
  }

  @override
  Widget build(BuildContext context) {
    final score = _intensityScore;
    return ConfettiOverlay(
      controller: _confettiCtrl,
      child: Scaffold(
        backgroundColor: const Color(0xFF080813),
        appBar: AppBar(
        backgroundColor: const Color(0xFF0E0E1E),
        elevation: 0,
        title: Column(
          children: [
            const Text('Workout in Progress',
                style: TextStyle(fontSize: 13, color: Colors.white60)),
            Text(
              _formatDuration(_secondsElapsed),
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
          ],
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white70),
          tooltip: 'End Workout',
          onPressed: () async {
            final exit = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: const Color(0xFF111122),
                title: const Text('End Workout?',
                    style: TextStyle(color: Colors.white)),
                content: const Text('Your progress will be lost if you exit now.',
                    style: TextStyle(color: Colors.white60)),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Keep Going',
                        style: TextStyle(color: Colors.white70)),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Discard'),
                  ),
                ],
              ),
            );
            if ((exit ?? false) && mounted) context.pop();
          },
        ),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withOpacity(0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🔥 ', style: TextStyle(fontSize: 14)),
                Text(
                  'BEAST $score',
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 1),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.calculate_outlined, color: Colors.white70),
            tooltip: 'Plate Calculator',
            onPressed: () => showPlateCalculator(context),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
            child: ElevatedButton(
              onPressed: _finishWorkout,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Finish ✓',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          itemCount: _exerciseSets.length,
          itemBuilder: (context, index) =>
              _buildExerciseCard(context, index),
        ),
      ),
    ));
  }

  Widget _buildExerciseCard(BuildContext context, int exerciseIndex) {
    final sets = _exerciseSets[exerciseIndex];
    final name = _exerciseNames[exerciseIndex];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF111122),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Exercise ${exerciseIndex + 1}: $name',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Column headers
            const Row(
              children: [
                SizedBox(
                  width: 36,
                  child: Text('Set',
                      style: TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text('kg',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Reps',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ),
                SizedBox(width: 8),
                SizedBox(width: 44), // space for tick button
              ],
            ),
            const SizedBox(height: 8),

            // Set rows
            ...sets.asMap().entries.map(
                  (e) => _buildSetRow(exerciseIndex, e.key, e.value),
                ),

            const SizedBox(height: 10),

            // Add Set button
            GestureDetector(
              onTap: () => _addSet(exerciseIndex),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppColors.primary.withOpacity(0.3),
                      style: BorderStyle.solid),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_rounded,
                        color: AppColors.primary, size: 16),
                    SizedBox(width: 4),
                    Text('Add Set',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetRow(int exerciseIndex, int setIndex, _SetData set) {
    final isCompleted = set.isCompleted;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isCompleted
            ? Colors.green.withOpacity(0.08)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: isCompleted
                ? Colors.green.withOpacity(0.3)
                : Colors.transparent),
      ),
      child: Row(
        children: [
          // Set number
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isCompleted
                  ? Colors.green.withOpacity(0.15)
                  : Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${setIndex + 1}',
              style: TextStyle(
                color: isCompleted ? Colors.green : Colors.white60,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Weight field
          Expanded(
            child: _inputField(set.weightCtrl, isCompleted),
          ),
          const SizedBox(width: 8),

          // Reps field
          Expanded(
            child: _inputField(set.repsCtrl, isCompleted),
          ),
          const SizedBox(width: 8),

          // Tick button — 48dp touch target (Material Android rule)
          SizedBox(
            width: 44,
            height: 44,
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(
                isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.check_circle_outline_rounded,
                color: isCompleted ? Colors.green : Colors.white30,
                size: 26,
              ),
              onPressed: () => _toggleSet(exerciseIndex, setIndex),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField(TextEditingController controller, bool isCompleted) {
    return TextFormField(
      controller: controller,
      textAlign: TextAlign.center,
      keyboardType: TextInputType.number,
      style: TextStyle(
        color: isCompleted ? Colors.green : Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        contentPadding:
            const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:
              BorderSide(color: AppColors.primary.withOpacity(0.6)),
        ),
      ),
    );
  }
}
