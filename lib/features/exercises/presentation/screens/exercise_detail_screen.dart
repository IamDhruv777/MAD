import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

import '../../../../core/constants/mock_exercises.dart';

ExerciseData _getExercise(String id) {
  return exerciseDb[id] ?? exerciseDb['chest_1']!;
}

String? _getDiagram(String id) {
  switch (id) {
    case 'chest_1': return 'assets/images/diagram_bench_press.png';
    case 'chest_2': return 'assets/images/diagram_incline_press.png';
    case 'chest_3': return 'assets/images/diagram_pushups.png';
    case 'chest_4': return 'assets/images/diagram_cable_crossover.png';
    case 'chest_5': return 'assets/images/diagram_dips.png';
    case 'back_1': return 'assets/images/diagram_deadlift.png';
    case 'back_2': return 'assets/images/diagram_pullups.png';
    case 'back_3': return 'assets/images/diagram_lat_pulldown.png';
    case 'back_4': return 'assets/images/diagram_barbell_row.png';
    case 'legs_1': return 'assets/images/diagram_squat.png';
    case 'legs_2': return 'assets/images/diagram_romanian_deadlift.png';
    case 'legs_3': return 'assets/images/diagram_leg_press.png';
    case 'shoulders_1': return 'assets/images/diagram_overhead_press.png';
    case 'shoulders_2': return 'assets/images/diagram_lateral_raises.png';
    default: return null;
  }
}

class ExerciseDetailScreen extends StatefulWidget {
  final String exerciseId;
  const ExerciseDetailScreen({super.key, required this.exerciseId});

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  bool _isFaved = false;

  @override
  Widget build(BuildContext context) {
    final ex = _getExercise(widget.exerciseId);

    return Scaffold(
      backgroundColor: const Color(0xFF080813),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(ex.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        actions: [
          IconButton(
            icon: Icon(
              _isFaved ? Icons.favorite : Icons.favorite_border,
              color: _isFaved ? Colors.redAccent : Colors.white70,
            ),
            onPressed: () => setState(() => _isFaved = !_isFaved),
          )
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Hero Banner ───────────────────────────────
            if (_getDiagram(ex.id) != null)
              Container(
                height: 300,
                width: double.infinity,
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.1))),
                ),
                child: Image.asset(_getDiagram(ex.id)!, fit: BoxFit.contain),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0)
            else
              Container(
                height: 220,
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withOpacity(0.3),
                      const Color(0xFF1A0800),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.primary.withOpacity(0.2)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(ex.emoji,
                        style: const TextStyle(fontSize: 64)),
                    const SizedBox(height: 8),
                    // Difficulty + Equipment badges
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _chip('⚡ ${ex.difficulty}', AppColors.primary),
                        const SizedBox(width: 8),
                        _chip('🏋️ ${ex.equipment}', Colors.blueGrey),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Name & Category ─────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: Text(ex.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w900)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: AppColors.primary.withOpacity(0.4)),
                        ),
                        child: Text(ex.category,
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ).animate().fadeIn(delay: 100.ms),

                  const SizedBox(height: 12),

                  // ── Muscle badges ───────────────────────
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _chip('🎯 ${ex.primaryMuscle}', AppColors.primary),
                      ...ex.secondaryMuscles
                          .map((m) => _chip(m, Colors.cyanAccent)),
                    ],
                  ).animate().fadeIn(delay: 150.ms),

                  const SizedBox(height: 32),

                  // ── Action Buttons ────────────────────────────────────
                  _sectionHeader('📋  Instructions'),
                  const SizedBox(height: 12),
                  ...ex.instructions.map((step) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(step,
                                  style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 15,
                                      height: 1.5)),
                            ),
                          ],
                        ),
                      )),

                  const SizedBox(height: 20),

                  // ── Pro Tips ────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: Colors.amber.withOpacity(0.25)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('💡  Pro Tips',
                            style: TextStyle(
                                color: Colors.amber,
                                fontWeight: FontWeight.bold,
                                fontSize: 14)),
                        const SizedBox(height: 8),
                        ...ex.tips.map((t) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text('• ${t['tip']}',
                                  style: const TextStyle(
                                      color: Colors.white60,
                                      fontSize: 13,
                                      height: 1.5)),
                            )),
                      ],
                    ),
                  ).animate(delay: 200.ms).fadeIn(duration: 400.ms),

                  const SizedBox(height: 24),

                  // ── Your History ────────────────────────
                  _sectionHeader('📅  Your History'),
                  const SizedBox(height: 12),
                  ...ex.history.asMap().entries.map((e) {
                    final i = e.key;
                    final h = e.value;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF111122),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.06)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.history_rounded,
                              color: AppColors.primary, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(h['log']!,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600)),
                          ),
                          Text(h['time']!,
                              style: const TextStyle(
                                  color: Colors.white38, fontSize: 12)),
                        ],
                      ),
                    ).animate(delay: (50 * i).ms).fadeIn(duration: 300.ms);
                  }),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Text(title,
        style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold));
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12)),
    );
  }
}
