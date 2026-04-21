import 'package:flutter/material.dart';

/// Renders a highly realistic photo-backed human body silhouette
/// with custom painted softened ellipses denoting active muscle groups.
class MuscleHeatmap extends StatelessWidget {
  final String primaryMuscle;
  final List<String> secondaryMuscles;

  const MuscleHeatmap({
    super.key,
    required this.primaryMuscle,
    required this.secondaryMuscles,
  });

  bool _isPrimary(String muscle) =>
      primaryMuscle.toLowerCase().contains(muscle.toLowerCase()) ||
      muscle.toLowerCase().contains(primaryMuscle.toLowerCase());

  bool _isSecondary(String muscle) => secondaryMuscles.any((s) =>
      s.toLowerCase().contains(muscle.toLowerCase()) ||
      muscle.toLowerCase().contains(s.toLowerCase()));

  Color _colorFor(String muscle) {
    if (_isPrimary(muscle)) return const Color(0xFFFF6B00); // Orange
    if (_isSecondary(muscle)) return Colors.cyanAccent; // Cyan
    return Colors.transparent;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: Row(
        children: [
          // Front Body Image
          Expanded(
            child: Column(
              children: [
                const Text('Front', style: TextStyle(color: Colors.white38, fontSize: 12)),
                const SizedBox(height: 8),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Base Human Silhouette Image
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/images/anatomy_front.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        // Front Muscles Overlay
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _MusclePainter(
                              muscles: _frontMuscles,
                              colorFunc: _colorFor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Back Body Image
          Expanded(
            child: Column(
              children: [
                const Text('Back', style: TextStyle(color: Colors.white38, fontSize: 12)),
                const SizedBox(height: 8),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/images/anatomy_back.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        // Back Muscles Overlay
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _MusclePainter(
                              muscles: _backMuscles,
                              colorFunc: _colorFor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Legend
          const SizedBox(width: 12),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _legendDot(const Color(0xFFFF6B00), 'Primary'),
              const SizedBox(height: 8),
              _legendDot(Colors.cyanAccent, 'Secondary'),
              const SizedBox(height: 8),
              _legendDot(Colors.white12, 'Inactive'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: color != Colors.white12
                ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 4)]
                : [],
          ),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }

  // --- ANATOMICAL COORDINATES & SHAPES FOR 1:1 SQUARE HUMAN IMAGE ---
  static const _frontMuscles = [
    _MuscleParams('Chest', 0.5, 0.32, 0.35, 0.15),
    _MuscleParams('Shoulders', 0.28, 0.28, 0.15, 0.15),
    _MuscleParams('Shoulders', 0.72, 0.28, 0.15, 0.15),
    _MuscleParams('Neck', 0.5, 0.20, 0.12, 0.08),
    _MuscleParams('Core', 0.5, 0.48, 0.22, 0.22),
    _MuscleParams('Biceps', 0.22, 0.45, 0.08, 0.16, 0.15),
    _MuscleParams('Biceps', 0.78, 0.45, 0.08, 0.16, -0.15),
    _MuscleParams('Forearms', 0.16, 0.60, 0.08, 0.15, 0.1),
    _MuscleParams('Forearms', 0.84, 0.60, 0.08, 0.15, -0.1),
    _MuscleParams('Quads', 0.40, 0.70, 0.16, 0.25, 0.05),
    _MuscleParams('Quads', 0.60, 0.70, 0.16, 0.25, -0.05),
    _MuscleParams('Calves', 0.39, 0.90, 0.12, 0.15),
    _MuscleParams('Calves', 0.61, 0.90, 0.12, 0.15),
  ];

  static const _backMuscles = [
    _MuscleParams('Traps', 0.5, 0.24, 0.25, 0.12),
    _MuscleParams('Rear Delts', 0.28, 0.28, 0.12, 0.12),
    _MuscleParams('Rear Delts', 0.72, 0.28, 0.12, 0.12),
    _MuscleParams('Lats', 0.5, 0.40, 0.3, 0.2),
    _MuscleParams('Lower Back', 0.5, 0.54, 0.18, 0.1),
    _MuscleParams('Triceps', 0.22, 0.45, 0.08, 0.16, 0.15),
    _MuscleParams('Triceps', 0.78, 0.45, 0.08, 0.16, -0.15),
    _MuscleParams('Forearms', 0.16, 0.60, 0.08, 0.15, 0.1),
    _MuscleParams('Forearms', 0.84, 0.60, 0.08, 0.15, -0.1),
    _MuscleParams('Glutes', 0.42, 0.62, 0.16, 0.14),
    _MuscleParams('Glutes', 0.58, 0.62, 0.16, 0.14),
    _MuscleParams('Hamstrings', 0.40, 0.76, 0.14, 0.18),
    _MuscleParams('Hamstrings', 0.60, 0.76, 0.14, 0.18),
    _MuscleParams('Calves', 0.39, 0.90, 0.12, 0.15),
    _MuscleParams('Calves', 0.61, 0.90, 0.12, 0.15),
  ];
}

class _MuscleParams {
  final String name;
  final double x;
  final double y;
  final double width;
  final double height;
  final double angle;

  const _MuscleParams(this.name, this.x, this.y, this.width, this.height, [this.angle = 0]);
}

class _MusclePainter extends CustomPainter {
  final List<_MuscleParams> muscles;
  final Color Function(String name) colorFunc;

  _MusclePainter({required this.muscles, required this.colorFunc});

  @override
  void paint(Canvas canvas, Size size) {
    for (var m in muscles) {
      final color = colorFunc(m.name);
      if (color == Colors.transparent) continue;

      canvas.save();
      // Translate to muscle center
      canvas.translate(size.width * m.x, size.height * m.y);
      // Rotate if necessary
      if (m.angle != 0) {
        canvas.rotate(m.angle);
      }

      // Draw soft blurred oval
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: size.width * m.width,
        height: size.height * m.height,
      );

      // Use a subtle opacity and strong blur so it "highlights" without looking like a rigid stamp
      final paint = Paint()
        ..color = color.withOpacity(0.65)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);

      canvas.drawOval(rect, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _MusclePainter oldDelegate) {
    // We ideally should check if primary/secondary muscles changed,
    // but returning true is fine for this lightweight painter.
    return true;
  }
}
