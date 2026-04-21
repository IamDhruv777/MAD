import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../../../core/theme/app_theme.dart';

class CalorieSummaryRing extends StatelessWidget {
  final int consumed;
  final int target;
  final double proteinProgress; // 0.0 to 1.0
  final double carbsProgress;
  final double fatsProgress;

  const CalorieSummaryRing({
    super.key,
    required this.consumed,
    required this.target,
    this.proteinProgress = 0.0,
    this.carbsProgress = 0.0,
    this.fatsProgress = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percentage = target > 0 ? (consumed / target).clamp(0.0, 1.0) : 0.0;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DAILY SUMMARY',
                    style: theme.textTheme.labelSmall?.copyWith(
                      letterSpacing: 2.0,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Kinetic Status',
                    style: theme.textTheme.headlineSmall,
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
                ),
                child: Text(
                  '${(percentage * 100).toInt()}% TARGET',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          // Main Ring
          CircularPercentIndicator(
            radius: 88.0,
            lineWidth: 12.0,
            animation: true,
            animationDuration: 1200,
            percent: percentage,
            circularStrokeCap: CircularStrokeCap.round,
            backgroundColor: theme.brightness == Brightness.dark 
                ? Colors.grey.shade900 
                : Colors.grey.shade200,
            progressColor: theme.colorScheme.primary,
            center: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${target - consumed > 0 ? target - consumed : 0}',
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    height: 1.0,
                  ),
                ),
                Text(
                  'KCAL LEFT',
                  style: theme.textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildMetric(context, consumed.toString(), 'Consumed'),
              Container(
                height: 30,
                width: 1,
                color: theme.dividerColor.withOpacity(0.2),
                margin: const EdgeInsets.symmetric(horizontal: 24),
              ),
              _buildMetric(context, target.toString(), 'Goal'),
            ],
          ),
          const SizedBox(height: 32),
          // Macros Setup
          Row(
            children: [
              Expanded(child: _buildMacroBar(context, 'Protein', proteinProgress, Colors.orangeAccent)),
              const SizedBox(width: 16),
              Expanded(child: _buildMacroBar(context, 'Carbs', carbsProgress, Colors.yellow)),
              const SizedBox(width: 16),
              Expanded(child: _buildMacroBar(context, 'Fats', fatsProgress, theme.colorScheme.error)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMetric(BuildContext context, String value, String label) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        Text(label.toUpperCase(), style: theme.textTheme.labelSmall?.copyWith(fontSize: 9)),
      ],
    );
  }

  Widget _buildMacroBar(BuildContext context, String label, double progress, Color color) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: color,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark ? Colors.grey.shade900 : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
