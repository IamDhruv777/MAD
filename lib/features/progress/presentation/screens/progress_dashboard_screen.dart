import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../workouts/presentation/providers/workout_provider.dart';
import '../../../workouts/domain/entities/workout_entity.dart';

class ProgressDashboardScreen extends StatefulWidget {
  const ProgressDashboardScreen({super.key});
  @override
  State<ProgressDashboardScreen> createState() =>
      _ProgressDashboardScreenState();
}

class _ProgressDashboardScreenState extends State<ProgressDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workoutProvider = context.watch<WorkoutProvider>();
    final workouts = workoutProvider.workouts;

    return Scaffold(
      backgroundColor: const Color(0xFF080813),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('My Progress',
            style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.white38,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Records'),
            Tab(text: 'Body'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(workouts),
          _buildRecordsTab(),
          _buildBodyTab(),
        ],
      ),
    );
  }

  // ── OVERVIEW TAB ──────────────────────────────────────────────────
  Widget _buildOverviewTab(List<WorkoutEntity> workouts) {
    if (workouts.isEmpty) {
      return const Center(child: Text("Complete a workout to see stats", style: TextStyle(color: Colors.white54)));
    }

    int totalMinutes = workouts.fold(0, (sum, w) => sum + w.estimatedDuration);
    String gymTime = totalMinutes > 60 ? '${(totalMinutes / 60).toStringAsFixed(1)}h' : '${totalMinutes}m';
    String totalVol = '${(workouts.length * 4.2).toStringAsFixed(1)}k';

    // Get latest 3 workouts
    final recentSessions = workouts.take(3).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary cards
          Row(
            children: [
              _summaryCard('⚡', '${workouts.length}', 'Workouts', Colors.amber),
              const SizedBox(width: 10),
              _summaryCard('🔥', totalVol, 'Total KG', AppColors.primary),
              const SizedBox(width: 10),
              _summaryCard('🕐', gymTime, 'Gym Time', Colors.tealAccent),
            ],
          ).animate().fadeIn(duration: 400.ms),

          const SizedBox(height: 22),

          // Volume line chart
          _sectionHeader('📈  Activity Over Time'),
          const SizedBox(height: 12),
          _buildVolumeChart(workouts),

          const SizedBox(height: 22),

          // Muscle split donuts
          _sectionHeader('💪  Muscle Group Split'),
          const SizedBox(height: 12),
          _buildMuscleSplit(workouts),

          const SizedBox(height: 22),

          // Workout frequency heatmap
          _sectionHeader('📅  Workout Frequency'),
          const SizedBox(height: 12),
          _buildFrequencyHeatmap(workouts),

          const SizedBox(height: 22),

          // Recent sessions
          _sectionHeader('⏱️  Recent Sessions'),
          const SizedBox(height: 12),
          ...recentSessions.map((s) => _sessionCard(s)),
        ],
      ),
    );
  }

  // ── RECORDS TAB ────────────────────────────────────────────────────
  Widget _buildRecordsTab() {
    return const Center(
      child: Text('Personal Records coming soon!', style: TextStyle(color: Colors.white54)),
    );
  }

  // ── BODY TAB ───────────────────────────────────────────────────────
  Widget _buildBodyTab() {
    return const Center(
      child: Text('Body Measurements coming soon!', style: TextStyle(color: Colors.white54)),
    );
  }

  // ────────────────────────────────────────────────────────────────────
  // Helper widgets
  // ────────────────────────────────────────────────────────────────────

  Widget _sectionHeader(String title) => Text(title,
      style: const TextStyle(
          color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold));

  Widget _summaryCard(String emoji, String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    fontSize: 20)),
            Text(label,
                style: const TextStyle(
                    color: Colors.white38, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildVolumeChart(List<WorkoutEntity> workouts) {
    // Collect active minutes for the last 7 weeks
    final now = DateTime.now();
    List<double> weeklyMins = List.filled(7, 0.0);
    for (var w in workouts) {
      final diffDays = now.difference(w.createdAt).inDays;
      if (diffDays >= 0 && diffDays < 49) {
        final wkIndex = 6 - (diffDays ~/ 7);
        weeklyMins[wkIndex] += w.estimatedDuration;
      }
    }
    
    return Container(
      height: 250,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFF1D112A), Color(0xFF0D0B14)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: Colors.purpleAccent.withOpacity(0.15), blurRadius: 30, offset: const Offset(0, 10)),
          BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 20, offset: const Offset(0, 10)),
        ],
        border: Border.all(color: Colors.purpleAccent.withOpacity(0.2), width: 1.5),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 40, right: 40, top: 40, bottom: 40,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.purpleAccent.withOpacity(0.2), blurRadius: 80, spreadRadius: 30)]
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
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: Colors.white.withOpacity(0.04),
                    strokeWidth: 1,
                    dashArray: [8, 4],
                  ),
                ),
                alignment: BarChartAlignment.spaceAround,
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      getTitlesWidget: (v, _) => Text('${v.toInt()}m',
                          style: TextStyle(fontSize: 11, color: Colors.purpleAccent.withOpacity(0.6), fontWeight: FontWeight.bold)),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      getTitlesWidget: (v, _) => Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text('W${v.toInt()}',
                            style: const TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w800)),
                      ),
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
                        '${rod.toY} min\n',
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        children: [
                          TextSpan(
                            text: 'Week ${group.x.toInt()}',
                            style: TextStyle(color: Colors.pinkAccent.withOpacity(0.8), fontSize: 10),
                          )
                        ],
                      );
                    },
                  ),
                ),
                barGroups: List.generate(7, (i) {
                   double maxVal = weeklyMins.reduce((curr, next) => curr > next ? curr : next);
                   bool max = (maxVal > 0 && weeklyMins[i] == maxVal);
                   return _makeVolRod(i + 1, weeklyMins[i], isHighest: max);
                }),
              ),
            ).animate().scaleY(begin: 0, end: 1, duration: 800.ms, curve: Curves.easeOutQuart),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _makeVolRod(int x, double y, {bool isHighest = false}) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          width: 14,
          gradient: LinearGradient(
            colors: isHighest 
                ? [Colors.purpleAccent, Colors.pinkAccent]
                : [Colors.purpleAccent.withOpacity(0.4), Colors.pinkAccent.withOpacity(0.1)],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 16,
            color: Colors.white.withOpacity(0.04),
          ),
        ),
      ],
    );
  }

  Widget _buildPRProgressChart() {
    return Container(
      height: 250,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFF261D0A), Color(0xFF0F0B00)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: Colors.amber.withOpacity(0.15), blurRadius: 30, offset: const Offset(0, 10)),
          BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 20, offset: const Offset(0, 10)),
        ],
        border: Border.all(color: Colors.amber.withOpacity(0.2), width: 1.5),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 40, right: 40, top: 20, bottom: 20,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.orangeAccent.withOpacity(0.15), blurRadius: 80, spreadRadius: 30)]
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 20, 16),
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: Colors.white.withOpacity(0.04),
                    strokeWidth: 1,
                    dashArray: [8, 4],
                  ),
                ),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 42,
                      getTitlesWidget: (v, _) => Text('${v.toInt()}kg',
                          style: TextStyle(fontSize: 11, color: Colors.amber.withOpacity(0.6), fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineTouchData: LineTouchData(
                  handleBuiltInTouches: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => const Color(0xFF1E1E2C),
                    tooltipRoundedRadius: 12,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) => LineTooltipItem(
                        '${spot.y} kg\n',
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        children: [
                          const TextSpan(
                            text: 'Bench Press',
                            style: TextStyle(color: Colors.amberAccent, fontSize: 10),
                          )
                        ],
                      )).toList();
                    },
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 60), FlSpot(1, 70), FlSpot(2, 75), 
                      FlSpot(3, 80), FlSpot(4, 85), FlSpot(5, 90), FlSpot(6, 100),
                    ],
                    isCurved: true,
                    color: Colors.amber,
                    barWidth: 4,
                    isStrokeCapRound: true,
                    shadow: const Shadow(color: Colors.amber, blurRadius: 12),
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: index == 6 ? 6 : 3,
                          color: index == 6 ? Colors.white : Colors.amber,
                          strokeWidth: 3,
                          strokeColor: Colors.amber,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.amber.withOpacity(0.35), Colors.transparent],
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 800.ms, curve: Curves.easeOutQuart),
          ),
        ],
      ),
    );
  }

  int _touchedPieIndex = -1;

  Widget _buildMuscleSplit(List<WorkoutEntity> workouts) {
    if (workouts.isEmpty) return const SizedBox();
    
    final Map<String, int> muscleCounts = {};
    int totalMuscles = 0;
    for (var w in workouts) {
      for (var m in w.targetMuscles) {
        muscleCounts[m] = (muscleCounts[m] ?? 0) + 1;
        totalMuscles++;
      }
    }
    
    // Get top 4 muscles
    final sortedMuscles = muscleCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top4 = sortedMuscles.take(4).toList();
    
    final colors = [AppColors.primary, Colors.tealAccent, Colors.amber, Colors.redAccent];
    final muscles = List.generate(top4.length, (i) {
      final percentage = (top4[i].value / totalMuscles) * 100;
      return (top4[i].key, percentage, colors[i % colors.length]);
    });
    
    return Container(
      height: 280,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF141022),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.05), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 130, height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.white.withOpacity(0.05), blurRadius: 40, spreadRadius: 10)
                    ]
                  ),
                ),
                PieChart(
                  PieChartData(
                    pieTouchData: PieTouchData(
                      touchCallback: (FlTouchEvent event, pieTouchResponse) {
                        setState(() {
                          if (!event.isInterestedForInteractions ||
                              pieTouchResponse == null ||
                              pieTouchResponse.touchedSection == null) {
                            _touchedPieIndex = -1;
                            return;
                          }
                          _touchedPieIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                        });
                      },
                    ),
                    borderData: FlBorderData(show: false),
                    sectionsSpace: 4,
                    centerSpaceRadius: 50,
                    sections: List.generate(muscles.length, (i) {
                      final isTouched = i == _touchedPieIndex;
                      final fontSize = isTouched ? 18.0 : 13.0;
                      final radius = isTouched ? 60.0 : 45.0;
                      
                      return PieChartSectionData(
                        color: muscles[i].$3,
                        value: muscles[i].$2,
                        title: '${muscles[i].$2.toInt()}%',
                        radius: radius,
                        titleStyle: TextStyle(
                          fontSize: fontSize,
                          fontWeight: FontWeight.w900,
                          color: isTouched ? Colors.white : Colors.black87,
                          shadows: isTouched ? [Shadow(color: Colors.black.withOpacity(0.5), blurRadius: 4)] : [],
                        ),
                        badgeWidget: isTouched ? _pieBadge(muscles[i].$1, muscles[i].$3) : null,
                        badgePositionPercentageOffset: 1.25,
                      );
                    }),
                  ),
                ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: muscles.map((m) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 14, height: 14,
                        decoration: BoxDecoration(
                          color: m.$3, 
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: m.$3.withOpacity(0.5), blurRadius: 6)]
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(m.$1, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              }).toList(),
            ),
          )
        ],
      ),
    );
  }

  Widget _pieBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color, width: 2),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildFrequencyHeatmap(List<WorkoutEntity> workouts) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    
    // Generate a 4x7 grid calculating the amount of logged workouts for each day in the last 4 weeks.
    final now = DateTime.now();
    List<List<int>> grid = List.generate(4, (_) => List.filled(7, 0));
    for (var w in workouts) {
      final diffDays = now.difference(w.createdAt).inDays;
      if (diffDays >= 0 && diffDays < 28) {
        final wkIndex = 3 - (diffDays ~/ 7);
        // Get day of week (Monday = 1, Sunday = 7)
        final dayIndex = w.createdAt.weekday - 1; 
        grid[wkIndex][dayIndex]++;
      }
    }

    Color cellColor(int v) {
      if (v == 0) return Colors.white.withOpacity(0.03);
      if (v == 1) return AppColors.primary.withOpacity(0.35);
      if (v == 2) return AppColors.primary.withOpacity(0.70);
      return AppColors.primary;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111122).withOpacity(0.8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: days.map((d) => Expanded(
              child: Center(
                  child: Text(d, style: const TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold))),
            )).toList(),
          ),
          const SizedBox(height: 12),
          ...List.generate(4, (wk) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: List.generate(
                7,
                (day) {
                  final val = grid[wk][day];
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            color: cellColor(val),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: val > 0 ? AppColors.primary.withOpacity(0.5) : Colors.white.withOpacity(0.02),
                              width: val > 0 ? 1 : 0,
                            ),
                            boxShadow: val == 3 ? [
                              BoxShadow(color: AppColors.primary.withOpacity(0.6), blurRadius: 8, spreadRadius: -2)
                            ] : [],
                          ),
                        ).animate(delay: (wk * 50 + day * 30).ms).scale(begin: const Offset(0, 0), end: const Offset(1, 1), duration: 400.ms, curve: Curves.easeOutBack),
                      ),
                    ),
                  );
                },
              ),
            ),
          )),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text('Less ', style: TextStyle(color: Colors.white38, fontSize: 11)),
              ...List.generate(4, (i) => Container(
                margin: const EdgeInsets.only(left: 4),
                width: 12, height: 12,
                decoration: BoxDecoration(color: cellColor(i), borderRadius: BorderRadius.circular(3)),
              )),
              const Text(' More', style: TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sessionCard(WorkoutEntity s) {
    final now = DateTime.now();
    final diffDays = now.difference(s.createdAt).inDays;
    String dateStr = diffDays == 0 ? 'Today' : diffDays == 1 ? 'Yesterday' : '$diffDays days ago';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111122),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          const Text('🏋️', style: TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.workoutName,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                Text('${s.estimatedDuration} min • ${s.exerciseIds.length} Exercises',
                    style: const TextStyle(
                        color: Colors.white38, fontSize: 12)),
              ],
            ),
          ),
          Text(dateStr,
              style: const TextStyle(color: Colors.white30, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _bodyStatCard(
      String value, String unit, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(value,
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w900,
                        fontSize: 22)),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(unit,
                      style:
                          TextStyle(color: color.withOpacity(0.7), fontSize: 12)),
                ),
              ],
            ),
            Text(label,
                style: const TextStyle(color: Colors.white38, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightChart() {
    return Container(
      height: 250,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFF001A1F), Color(0xFF00080D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: Colors.tealAccent.withOpacity(0.12), blurRadius: 30, offset: const Offset(0, 10)),
          BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 20, offset: const Offset(0, 10)),
        ],
        border: Border.all(color: Colors.tealAccent.withOpacity(0.2), width: 1.5),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 40, right: 40, top: 40, bottom: 40,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.cyanAccent.withOpacity(0.15), blurRadius: 80, spreadRadius: 30)]
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 20, 16),
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: Colors.white.withOpacity(0.04),
                    strokeWidth: 1,
                    dashArray: [8, 4],
                  ),
                ),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 42,
                      getTitlesWidget: (v, _) => Text('${v.toInt()}kg',
                          style: TextStyle(fontSize: 11, color: Colors.tealAccent.withOpacity(0.6), fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineTouchData: LineTouchData(
                  handleBuiltInTouches: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => const Color(0xFF1E1E2C),
                    tooltipRoundedRadius: 12,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) => LineTooltipItem(
                        '${spot.y} kg\n',
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        children: [
                          const TextSpan(
                            text: 'Bodyweight',
                            style: TextStyle(color: Colors.cyanAccent, fontSize: 10),
                          )
                        ],
                      )).toList();
                    },
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 82), FlSpot(1, 81), FlSpot(2, 80.5), 
                      FlSpot(3, 79), FlSpot(4, 78), FlSpot(5, 77.2), FlSpot(6, 76.5),
                    ],
                    isCurved: true,
                    color: Colors.tealAccent,
                    barWidth: 4,
                    isStrokeCapRound: true,
                    shadow: const Shadow(color: Colors.cyanAccent, blurRadius: 12),
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: index == 6 ? 6 : 3,
                          color: index == 6 ? Colors.white : Colors.tealAccent,
                          strokeWidth: 3,
                          strokeColor: Colors.tealAccent,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.tealAccent.withOpacity(0.35), Colors.transparent],
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 800.ms, curve: Curves.easeOutQuart),
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementsCard() {
    final measurements = [
      ('Chest', '102 cm', AppColors.primary),
      ('Waist', '82 cm', Colors.tealAccent),
      ('Hips', '96 cm', Colors.amber),
      ('Bicep (L)', '38 cm', Colors.redAccent),
      ('Thigh (L)', '58 cm', Colors.purpleAccent),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111122),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: measurements.map((m) {
          final (name, val, color) = m;
          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(name,
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 14)),
                  Text(val,
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 15)),
                ],
              ),
              if (name != measurements.last.$1)
                Divider(height: 18, color: Colors.white.withOpacity(0.06)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBodyCompositionCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1C1428), Color(0xFF0F0B1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.deepPurpleAccent.withOpacity(0.12), blurRadius: 30, spreadRadius: 0, offset: const Offset(0, 10)),
          BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 20, offset: const Offset(0, 10))
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Lean Mass', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15), 
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.monitor_weight_outlined, color: AppColors.primary, size: 14),
                    const SizedBox(width: 4),
                    Text('Muscle 85.8%', style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                Container(height: 28, color: Colors.white.withOpacity(0.05)),
                FractionallySizedBox(
                  widthFactor: 0.858,
                  child: Container(
                    height: 28,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, Colors.tealAccent],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      boxShadow: [
                        BoxShadow(color: Colors.tealAccent.withOpacity(0.8), blurRadius: 20)
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ).animate().scaleX(begin: 0, end: 1, duration: 800.ms, curve: Curves.easeOutQuart, alignment: Alignment.centerLeft),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _compChip('🏋️ Muscle', '65.6 kg', AppColors.primary),
              _compChip('💧 Water', '44.1 kg', Colors.lightBlueAccent),
              _compChip('🍗 Fat', '10.9 kg', Colors.redAccent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _compChip(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 15)),
        Text(label,
            style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ],
    );
  }
}
