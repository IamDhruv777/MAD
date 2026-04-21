import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class RestTimerSheet extends StatefulWidget {
  final int durationSeconds;
  
  const RestTimerSheet({super.key, this.durationSeconds = 90});

  @override
  State<RestTimerSheet> createState() => _RestTimerSheetState();
}

class _RestTimerSheetState extends State<RestTimerSheet> with SingleTickerProviderStateMixin {
  late int _remaining;
  Timer? _timer;
  late AnimationController _breatheCtrl;

  @override
  void initState() {
    super.initState();
    _remaining = widget.durationSeconds;
    
    _breatheCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4), // 4s in, 4s out
    )..repeat(reverse: true);

    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (_remaining > 0) {
          _remaining--;
        } else {
          _timer?.cancel();
          Navigator.pop(context); // Auto close when done
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breatheCtrl.dispose();
    super.dispose();
  }

  void _addTime(int seconds) {
    setState(() => _remaining += seconds);
  }

  void _skip() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final progress = _remaining / widget.durationSeconds;
    final mins = _remaining ~/ 60;
    final secs = _remaining % 60;
    
    return Container(
      height: 380,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0A14), // Very dark
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(color: Color(0x44FF6B00), blurRadius: 40, offset: Offset(0, -10)),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer breathing ring
                AnimatedBuilder(
                  animation: _breatheCtrl,
                  builder: (_, __) {
                    final scale = 1.0 + (_breatheCtrl.value * 0.15);
                    final opacity = 0.1 + (_breatheCtrl.value * 0.1);
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 180, height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withOpacity(opacity),
                        ),
                      ),
                    );
                  },
                ),
                
                // Countdown ring
                SizedBox(
                  width: 150, height: 150,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 6,
                    backgroundColor: Colors.white10,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                
                // Timer text
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                     Text(
                      '$mins:${secs.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _breatheCtrl,
                      builder: (_, __) {
                        final isBreatheIn = _breatheCtrl.status == AnimationStatus.forward;
                        return Text(
                          isBreatheIn ? 'Breathe In' : 'Breathe Out',
                          style: TextStyle(
                            color: AppColors.primary.withOpacity(0.8),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _timerBtn('-30s', () => _addTime(-30), isOutline: true),
              _timerBtn('+30s', () => _addTime(30), isOutline: true),
              _timerBtn('Skip', _skip, isAccent: true),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _timerBtn(String label, VoidCallback onTap, {bool isAccent = false, bool isOutline = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isAccent ? AppColors.primary : (isOutline ? Colors.transparent : Colors.white10),
          borderRadius: BorderRadius.circular(16),
          border: isOutline ? Border.all(color: Colors.white24) : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isAccent ? Colors.white : Colors.white70,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

void showRestTimer(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const RestTimerSheet(),
  );
}
