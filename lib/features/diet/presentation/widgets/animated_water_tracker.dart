import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../features/water_tracker/presentation/providers/water_provider.dart';

class AnimatedWaterTracker extends StatelessWidget {
  const AnimatedWaterTracker({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<WaterProvider>(
      builder: (context, provider, child) {
        final amountConsumed = provider.todayLog?.totalMl ?? 0;
        final dailyGoal = provider.todayLog?.dailyGoalMl ?? 2000;
        final glassesConsumed = (amountConsumed / 250).floor();
        final totalGlasses = (dailyGoal / 250).ceil();

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HYDRATION',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$glassesConsumed of $totalGlasses glasses',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.water_drop,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                ],
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                children: List.generate(totalGlasses, (index) {
                  final isConsumed = index < glassesConsumed;
                  return _WaterGlass(
                    isConsumed: isConsumed,
                    onTap: () {
                      if (!isConsumed) {
                        HapticFeedback.lightImpact();
                        provider.addWater(250);
                      }
                    },
                  );
                }),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'TAP TO LOG 250ML',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.0,
                    fontSize: 9,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WaterGlass extends StatefulWidget {
  final bool isConsumed;
  final VoidCallback onTap;

  const _WaterGlass({
    required this.isConsumed,
    required this.onTap,
  });

  @override
  State<_WaterGlass> createState() => _WaterGlassState();
}

class _WaterGlassState extends State<_WaterGlass> {
  bool _isTappedDown = false;

  void _handleTapDown(TapDownDetails details) {
    if (!widget.isConsumed) {
      setState(() => _isTappedDown = true);
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (!widget.isConsumed) {
      setState(() => _isTappedDown = false);
      widget.onTap();
    }
  }

  void _handleTapCancel() {
    if (!widget.isConsumed) {
      setState(() => _isTappedDown = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: Matrix4.identity()..scale(_isTappedDown ? 0.9 : 1.0),
        width: 44,
        height: 60,
        decoration: BoxDecoration(
          color: widget.isConsumed 
              ? theme.colorScheme.primary 
              : theme.brightness == Brightness.dark 
                  ? Colors.grey.shade900 
                  : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.isConsumed ? Colors.transparent : theme.dividerColor.withOpacity(0.1),
          ),
          boxShadow: widget.isConsumed ? [
            BoxShadow(
              color: theme.colorScheme.primary.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ] : [],
        ),
        child: Center(
          child: Icon(
            Icons.local_drink,
            color: widget.isConsumed 
                ? theme.colorScheme.onPrimary 
                : theme.disabledColor.withOpacity(0.3),
            size: 24,
          ),
        ),
      ).animate(target: widget.isConsumed ? 1 : 0).shimmer(duration: 800.ms),
    );
  }
}
