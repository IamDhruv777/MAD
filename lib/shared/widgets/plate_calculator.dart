import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Visual barbell plate calculator.
/// Shows a barbell graphic with the correct plates rendered for a given weight.
class PlateCalculatorSheet extends StatefulWidget {
  final double initialWeight;
  const PlateCalculatorSheet({super.key, this.initialWeight = 60});

  @override
  State<PlateCalculatorSheet> createState() => _PlateCalculatorSheetState();
}

class _PlateCalculatorSheetState extends State<PlateCalculatorSheet> {
  late double _weight;
  late TextEditingController _ctrl;

  // Available plate sizes (kg, each side)
  static const _plates = [20.0, 15.0, 10.0, 5.0, 2.5, 1.25];
  static const _barWeight = 20.0; // Standard barbell

  static final _plateColors = {
    20.0: const Color(0xFFE53935), // Red
    15.0: Color(0xFFFFB300), // Yellow
    10.0: Color(0xFF1E88E5), // Blue
    5.0:  Color(0xFF43A047), // Green
    2.5:  Color(0xFFFFFFFF), // White
    1.25: Color(0xFF9E9E9E), // Grey
  };

  @override
  void initState() {
    super.initState();
    _weight = widget.initialWeight;
    _ctrl = TextEditingController(text: _weight.toStringAsFixed(1));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<double> _calcPlates(double totalWeight) {
    final result = <double>[];
    double remaining = (totalWeight - _barWeight) / 2;
    if (remaining <= 0) return result;
    for (final plate in _plates) {
      while (remaining >= plate) {
        result.add(plate);
        remaining -= plate;
        remaining = double.parse(remaining.toStringAsFixed(3));
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final plates = _calcPlates(_weight);
    final isValid = _weight >= _barWeight;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFF0E0E1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 36, height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          const Text('🏋️ Plate Calculator',
              style: TextStyle(
                  color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Bar: ${_barWeight.toInt()}kg · Each side shown',
              style: const TextStyle(color: Colors.white38, fontSize: 12)),
          const SizedBox(height: 16),

          // Weight input
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.07),
                    suffix: const Text('kg', style: TextStyle(color: Colors.white38)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.primary.withOpacity(0.6)),
                    ),
                  ),
                  onChanged: (v) {
                    final parsed = double.tryParse(v);
                    if (parsed != null && parsed > 0) {
                      setState(() => _weight = parsed);
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              // Quick adjust buttons
              Column(
                children: [
                  _adjBtn('+2.5', () => _adjust(2.5)),
                  const SizedBox(height: 4),
                  _adjBtn('-2.5', () => _adjust(-2.5)),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Barbell visualization
          if (!isValid)
            const Center(
              child: Text('Weight must be ≥ 20kg (bar weight)',
                  style: TextStyle(color: Colors.red, fontSize: 12)),
            )
          else ...[
            const Text('Load per side:',
                style: TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(height: 12),
            _buildBarbell(plates),
            const SizedBox(height: 16),
            if (plates.isEmpty)
              const Center(
                child: Text('Bar only (20kg)',
                    style: TextStyle(color: Colors.white60)),
              )
            else
              _buildPlateList(plates),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _adjBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
        ),
        child: Text(label,
            style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12)),
      ),
    );
  }

  void _adjust(double delta) {
    setState(() {
      _weight = (_weight + delta).clamp(0, 500);
      _ctrl.text = _weight.toStringAsFixed(1);
    });
  }

  Widget _buildBarbell(List<double> plates) {
    return SizedBox(
      height: 60,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Left collar
          Container(
            width: 10, height: 30,
            decoration: BoxDecoration(
              color: Colors.grey.shade600,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Plates (reversed, biggest outside)
          ...plates.reversed.map((p) => _plateTile(p)),
          // Bar center
          Container(
            width: 60, height: 12,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                Colors.grey.shade500,
                Colors.grey.shade300,
                Colors.grey.shade500,
              ]),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Plates (smallest outside)
          ...plates.map((p) => _plateTile(p)),
          // Right collar
          Container(
            width: 10, height: 30,
            decoration: BoxDecoration(
              color: Colors.grey.shade600,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _plateTile(double kg) {
    final color = _plateColors[kg] ?? Colors.grey;
    final height = 25.0 + (kg / 20.0) * 20.0;
    final width = 6.0 + (kg / 20.0) * 4.0;
    return Container(
      width: width.clamp(6.0, 14.0),
      height: height.clamp(28.0, 54.0),
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
        boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 4)],
      ),
    );
  }

  Widget _buildPlateList(List<double> plates) {
    // Count occurrences
    final counts = <double, int>{};
    for (final p in plates) {
      counts[p] = (counts[p] ?? 0) + 1;
    }

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: counts.entries.map((e) {
        final color = _plateColors[e.key] ?? Colors.grey;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.5)),
          ),
          child: Text(
            '${e.value}× ${e.key}kg',
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        );
      }).toList(),
    );
  }
}

/// Helper to show the plate calculator as a bottom sheet
void showPlateCalculator(BuildContext context, {double initialWeight = 60}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => PlateCalculatorSheet(initialWeight: initialWeight),
  );
}
