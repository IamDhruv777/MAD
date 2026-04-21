import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import 'package:provider/provider.dart';
import '../providers/water_provider.dart';

class WaterTrackerScreen extends StatefulWidget {
  const WaterTrackerScreen({super.key});

  @override
  State<WaterTrackerScreen> createState() => _WaterTrackerScreenState();
}

class _WaterTrackerScreenState extends State<WaterTrackerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;

  final List<String> _weekDays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  void _addWater(int ml) {
    HapticFeedback.lightImpact();
    context.read<WaterProvider>().addWater(ml);
  }

  void _showCustomAmount() {
    int customMl = 300;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1C2E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) {
        return StatefulBuilder(
          builder: (ctx, setModalState) => Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Custom Amount',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
                const SizedBox(height: 20),
                Text('$customMl ml',
                    style: TextStyle(
                        color: Colors.lightBlueAccent,
                        fontSize: 40,
                        fontWeight: FontWeight.w900)),
                Slider(
                  value: customMl.toDouble(),
                  min: 50,
                  max: 1000,
                  divisions: 19,
                  activeColor: Colors.lightBlueAccent,
                  inactiveColor: Colors.white12,
                  onChanged: (v) => setModalState(() => customMl = v.round()),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlueAccent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _addWater(customMl);
                    },
                    child: Text('Add $customMl ml',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WaterProvider>();
    final todayLog = provider.todayLog;
    final currentMl = todayLog?.totalMl.toDouble() ?? 0.0;
    final goalMl = todayLog?.dailyGoalMl.toDouble() ?? 2500.0;
    
    final progress = (currentMl / goalMl).clamp(0.0, 1.0);
    final remaining = (goalMl - currentMl).clamp(0.0, goalMl);
    final pct = (progress * 100).toInt();

    final logs = todayLog?.logs.reversed.toList() ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Hydration Hub',
            style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // ── Ring + Status ────────────────────────────
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0D1B3E), Color(0xFF0A2444)],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.lightBlueAccent.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.lightBlueAccent.withOpacity(0.1),
                    blurRadius: 30,
                    spreadRadius: -5,
                  )
                ],
              ),
              child: Column(
                children: [
                  CircularPercentIndicator(
                    radius: 110,
                    lineWidth: 18,
                    animation: true,
                    animationDuration: 800,
                    percent: progress,
                    circularStrokeCap: CircularStrokeCap.round,
                    progressColor: Colors.lightBlueAccent,
                    backgroundColor: Colors.white.withOpacity(0.07),
                    center: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedBuilder(
                          animation: _waveController,
                          builder: (_, __) => Text('💧',
                              style: TextStyle(
                                  fontSize:
                                      28 + 4 * _waveController.value)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${(currentMl / 1000).toStringAsFixed(1)}L',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'of ${(goalMl / 1000).toStringAsFixed(1)}L',
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: progress >= 1
                                ? Colors.greenAccent.withOpacity(0.2)
                                : Colors.lightBlueAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            progress >= 1 ? '✅ Goal Reached!' : '$pct%',
                            style: TextStyle(
                              color: progress >= 1
                                  ? Colors.greenAccent
                                  : Colors.lightBlueAccent,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Stats Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _statChip('💧 Drunk',
                          '${(currentMl / 1000).toStringAsFixed(1)}L'),
                      _statChip('🎯 Goal',
                          '${(goalMl / 1000).toStringAsFixed(1)}L'),
                      _statChip(
                          '⬆️ Left', '${(remaining / 1000).toStringAsFixed(1)}L'),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),

            // ── Quick Add Buttons ─────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _addBtn(context, 150, '🥛', 'Sip'),
                  _addBtn(context, 250, '☕', 'Glass'),
                  _addBtn(context, 500, '🍶', 'Bottle'),
                  _addBtn(context, 750, '🧴', 'Large'),
                  GestureDetector(
                    onTap: _showCustomAmount,
                    child: _addTileWidget('✏️', 'Custom',
                        border: true),
                  ),
                ],
              ),
            ).animate(delay: 100.ms).fadeIn(duration: 400.ms),

            const SizedBox(height: 24),

            // ── Weekly Chart ──────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF141428),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Text('📅  Weekly Hydration',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 190,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0A1426), Color(0xFF050A16)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(color: Colors.lightBlueAccent.withOpacity(0.15), blurRadius: 24, spreadRadius: -5, offset: const Offset(0, 8)),
                          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                        border: Border.all(color: Colors.lightBlueAccent.withOpacity(0.1), width: 1.5),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            left: 30, right: 30, top: 40, bottom: 40,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: Colors.lightBlueAccent.withOpacity(0.15), blurRadius: 60, spreadRadius: 20)]
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 24, 20, 16),
                            child: BarChart(
                              BarChartData(
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  getDrawingHorizontalLine: (value) => FlLine(
                                    color: Colors.white.withOpacity(0.04),
                                    strokeWidth: 1,
                                    dashArray: [8, 4],
                                  ),
                                ),
                                alignment: BarChartAlignment.spaceAround,
                                titlesData: FlTitlesData(
                                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 34,
                                      getTitlesWidget: (val, meta) {
                                        if (val < 0 || val >= _weekDays.length) return const SizedBox();
                                        final isToday = val.toInt() == 6;
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 10),
                                          child: Text(_weekDays[val.toInt()], 
                                            style: TextStyle(
                                              color: isToday ? Colors.lightBlueAccent : Colors.white54, 
                                              fontSize: 12, 
                                              fontWeight: isToday ? FontWeight.w900 : FontWeight.w600,
                                              shadows: isToday ? [Shadow(color: Colors.lightBlueAccent, blurRadius: 8)] : [],
                                            )),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                borderData: FlBorderData(show: false),
                                barTouchData: BarTouchData(
                                  touchTooltipData: BarTouchTooltipData(
                                    getTooltipColor: (_) => const Color(0xFF1E1E2C),
                                    tooltipRoundedRadius: 12,
                                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                      return BarTooltipItem(
                                        '${rod.toY.toInt()} ml\n',
                                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                        children: [
                                          const TextSpan(
                                            text: 'Hydration',
                                            style: TextStyle(color: Colors.lightBlueAccent, fontSize: 10, fontWeight: FontWeight.normal),
                                          )
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                barGroups: List.generate(7, (i) {
                                  final isToday = i == 6;
                                  final val = isToday ? currentMl : 0.0;
                                  return BarChartGroupData(
                                    x: i,
                                    barRods: [
                                      BarChartRodData(
                                        toY: val,
                                        width: 14,
                                        gradient: LinearGradient(
                                          colors: isToday 
                                              ? [Colors.lightBlueAccent, Colors.blue]
                                              : [Colors.lightBlueAccent.withOpacity(0.4), Colors.blue.withOpacity(0.1)],
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                        ),
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                                        backDrawRodData: BackgroundBarChartRodData(
                                          show: true,
                                          toY: 3000,
                                          color: Colors.white.withOpacity(0.04),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ),
                            ).animate().scaleY(begin: 0, end: 1, duration: 800.ms, curve: Curves.easeOutQuart),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('7-day average: ${(currentMl / 7 / 1000).toStringAsFixed(1)} L / day',
                        style: const TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
            ).animate(delay: 150.ms).fadeIn(duration: 400.ms),

            const SizedBox(height: 24),

            // ── Hydration Tips ────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: Colors.tealAccent.withOpacity(0.25)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('💡  Hydration Tips',
                        style: TextStyle(
                            color: Colors.tealAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                    const SizedBox(height: 10),
                    ...[
                      '🏋️  Drink 500ml 30 min before your workout',
                      '⏱️  Aim for 150–250ml every 20 min during exercise',
                      '🌅  Start with 500ml first thing in the morning',
                    ].map((t) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(t,
                              style: const TextStyle(
                                  color: Colors.white60, fontSize: 13)),
                        )),
                  ],
                ),
              ),
            ).animate(delay: 200.ms).fadeIn(duration: 400.ms),

            const SizedBox(height: 24),

            // ── Today's Log ───────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Today\'s Log',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                  const SizedBox(height: 12),
                  ...logs.asMap().entries.map((e) {
                    final i = e.key;
                    final log = e.value;
                    final icon = log.ml <= 250 ? '🥛' : log.ml <= 500 ? '🍶' : '🧴';
                    final timeStr = TimeOfDay.fromDateTime(log.time).format(context);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141428),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: Colors.lightBlueAccent.withOpacity(0.1)),
                      ),
                      child: Row(
                        children: [
                          Text(icon,
                              style: const TextStyle(fontSize: 22)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${log.ml} ml',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold)),
                                Text(timeStr,
                                    style: const TextStyle(
                                        color: Colors.white38, fontSize: 12)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.lightBlueAccent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                                '+${log.ml} ml',
                                style: const TextStyle(
                                    color: Colors.lightBlueAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ).animate(delay: (50 * i).ms).fadeIn(duration: 300.ms);
                  }),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _statChip(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        Text(label,
            style: const TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }

  Widget _addBtn(BuildContext context, int ml, String emoji, String label) {
    return GestureDetector(
      onTap: () => _addWater(ml),
      child: _addTileWidget(emoji, label),
    );
  }

  Widget _addTileWidget(String emoji, String label, {bool border = false}) {
    return Container(
      width: 62,
      height: 78,
      decoration: BoxDecoration(
        color: border
            ? Colors.transparent
            : Colors.lightBlueAccent.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: border
              ? Colors.white24
              : Colors.lightBlueAccent.withOpacity(0.2),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
