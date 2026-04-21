import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../workouts/presentation/providers/workout_provider.dart';
import '../../../workouts/domain/entities/workout_entity.dart';
import '../../../../features/water_tracker/presentation/providers/water_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _pulseCtrl;

  final List<String> _motivationalQuotes = [
    '"No pain, no gain."',
    '"Train insane or remain the same."',
    '"Sweat is fat crying."',
    '"Your only limit is you."',
    '"Push yourself — no one else will do it for you."',
  ];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String get _todayQuote {
    return _motivationalQuotes[DateTime.now().weekday % _motivationalQuotes.length];
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final workoutProvider = context.watch<WorkoutProvider>();
    final waterProvider = context.watch<WaterProvider>();
    
    final workouts = workoutProvider.workouts;
    final totalWorkouts = workouts.length;
    
    final now = DateTime.now();
    final todayWorkouts = workouts.where((w) => 
      w.createdAt.year == now.year && 
      w.createdAt.month == now.month && 
      w.createdAt.day == now.day
    ).length;
    
    int totalDuration = workouts.fold(0, (sum, w) => sum + w.estimatedDuration);
    String avgDuration = totalWorkouts > 0 ? (totalDuration / totalWorkouts / 60).toStringAsFixed(1) + 'h' : '0h';
    String totalVolume = workouts.isEmpty ? '0' : '${workouts.length * 4.2}k';
    
    final currentWaterMl = waterProvider.todayLog?.totalMl ?? 0;
    final waterLiters = (currentWaterMl / 1000).toStringAsFixed(1);
    
    final streak = auth.user?.streakCount ?? 0;
    final bestStreak = auth.user?.longestStreak ?? 0;

    final firstName = (auth.user?.name ?? 'Athlete').split(' ').first;

    return Scaffold(
      backgroundColor: const Color(0xFF080813),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // ── Header ─────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_greeting()},',
                                  style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 14,
                                      letterSpacing: 0.5),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Text(
                                      '$firstName! ',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 26,
                                          fontWeight: FontWeight.w900),
                                    ),
                                    const Text('💪', style: TextStyle(fontSize: 22)),
                                  ],
                                ),
                                // XP Gamification Badge
                                _buildLevelBadge().animate().fadeIn(delay: 300.ms),
                              ],
                            ),
                          ),
                          // Notification bell
                          _iconBtn(Icons.notifications_outlined, 'Notifs', () {}),
                          const SizedBox(width: 8),
                          // Avatar
                          GestureDetector(
                            onTap: () => context.push('/profile'),
                            child: CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.primary,
                              child: Text(
                                firstName[0].toUpperCase(),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18),
                              ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 400.ms),
                    ),
                  ),

                  // ── Streak Card ────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: GestureDetector(
                        onTap: () => context.push('/progress'),
                        child: AnimatedBuilder(
                          animation: _pulseCtrl,
                          builder: (_, child) => Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFFFF6B00),
                                  Color.lerp(const Color(0xFFFF6B00),
                                      const Color(0xFFB03000), _pulseCtrl.value)!,
                                  const Color(0xFF2A0A00),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(
                                      0.3 + 0.15 * _pulseCtrl.value),
                                  blurRadius:
                                      20 + 10 * _pulseCtrl.value,
                                  spreadRadius: -4,
                                ),
                              ],
                            ),
                            child: child,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Row(
                                        children: [
                                          Icon(Icons.local_fire_department,
                                              color: Colors.amber, size: 16),
                                          SizedBox(width: 4),
                                          Text('Current Streak',
                                              style: TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 12,
                                                  letterSpacing: 1)),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text('$streak Days',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 32,
                                              fontWeight: FontWeight.w900)),
                                      const SizedBox(height: 4),
                                      const Text('🔥 Keep going! You\'re on fire',
                                          style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 13)),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.black26,
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                      child: Text('Best: $bestStreak days',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                    const SizedBox(height: 12),
                                    // Flame icons row
                                    Row(
                                      children: List.generate(
                                        7,
                                        (i) {
                                          int activeFlames = streak > 7 ? 7 : streak;
                                          return Padding(
                                            padding: const EdgeInsets.only(left: 3),
                                            child: Text(i < activeFlames ? '🔥' : '⬜',
                                                style: const TextStyle(
                                                    fontSize: 14)),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ).animate(delay: 100.ms).fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),
                    ),
                  ),

                  // ── Today's Workout Preview Card ───────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: GestureDetector(
                        onTap: () => context.push('/active-workout?workoutId=today'),
                        child: _glassCard(
                          child: Row(
                            children: [
                              Container(
                                width: 50, height: 50,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(Icons.play_arrow_rounded, color: AppColors.primary, size: 28),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('UP NEXT', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                                    const SizedBox(height: 4),
                                    Text(workouts.isEmpty ? 'First Workout' : 'Next Session', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 2),
                                    Text(workouts.isEmpty ? 'Start your fitness journey' : 'Tap to begin', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 16),
                            ],
                          ),
                        ),
                      ).animate(delay: 120.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                    ),
                  ),

                  // ── Today Stats Row ────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        children: [
                          _statCard(context, '💪', '$todayWorkouts/1', 'Workouts',
                              AppColors.primary),
                          const SizedBox(width: 10),
                          _statCard(context, '🔥', '0', 'Calories',
                              Colors.red),
                          const SizedBox(width: 10),
                          _statCard(context, '💧', '${waterLiters}L', 'Water',
                              Colors.lightBlueAccent),
                        ],
                      ).animate(delay: 150.ms).fadeIn(duration: 400.ms),
                    ),
                  ),

                  // ── Quick Actions ──────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle('Quick Actions'),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 15,
                            runSpacing: 16,
                            alignment: WrapAlignment.center,
                            children: [
                              _quickAction('🏋️', 'Start\nWorkout',
                                  AppColors.primary, () => context.push('/workouts')),
                              _quickAction('🍎', 'Diet &\nNutrition',
                                  Colors.redAccent, () => context.push('/diet')),
                              _quickAction('📚', 'Exercise\nLibrary',
                                  Colors.teal, () => context.push('/exercises')),
                              _quickAction('💧', 'Water\nTracker',
                                  Colors.lightBlueAccent, () => context.push('/water-tracker')),
                              _quickAction('📈', 'Progress',
                                  Colors.greenAccent, () => context.push('/progress')),
                              _quickAction('📅', 'Schedule',
                                  Colors.amber, () => context.push('/schedule')),
                            ],
                          ),
                        ],
                      ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
                    ),
                  ),

                  // ── Motivational Quote ─────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.deepPurple.withOpacity(0.25),
                              Colors.indigo.withOpacity(0.15),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: Colors.deepPurpleAccent.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Text('✨', style: TextStyle(fontSize: 24)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _todayQuote,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontStyle: FontStyle.italic,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ).animate(delay: 250.ms).fadeIn(duration: 400.ms),
                    ),
                  ),

                  // ── Activity Rings ─────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle('Today\'s Activity Rings'),
                          const SizedBox(height: 14),
                          _glassCard(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _activityRing('Move', todayWorkouts > 0 ? 0.4 : 0.0, Colors.red, '${todayWorkouts * 320}\ncal'),
                                _activityRing('Exercise', todayWorkouts > 0 ? 0.65 : 0.0, Colors.greenAccent, '${todayWorkouts * 45}\nmin'),
                                _activityRing('Stand', todayWorkouts > 0 ? 0.8 : 0.0, Colors.lightBlueAccent, todayWorkouts > 0 ? '8\nhrs' : '0\nhrs'),
                              ],
                            ),
                          ),
                        ],
                      ).animate(delay: 300.ms).fadeIn(duration: 400.ms),
                    ),
                  ),

                  // ── Weekly Volume Chart ────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _sectionTitle('Weekly Activity'),
                              const Text('min', style: TextStyle(color: Colors.white38, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _glassCard(
                            padding: workouts.isEmpty ? const EdgeInsets.all(40) : const EdgeInsets.all(20),
                            child: workouts.isEmpty 
                              ? const Center(child: Text('No chart data yet', style: TextStyle(color: Colors.white54)))
                              : _buildVolumeChart(_getPast7DaysActivity(workouts)),
                          ),
                        ],
                      ).animate(delay: 350.ms).fadeIn(duration: 400.ms),
                    ),
                  ),

                  // ── My Stats ──────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle('My Stats'),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _bigStatCard(
                                    '🏆', '$bestStreak', 'Best Streak', 'days',
                                    const Color(0xFF1A1500), Colors.amber),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _bigStatCard(
                                    '⚡', '$totalWorkouts', 'Total Workouts', '',
                                    const Color(0xFF001A0A), Colors.greenAccent),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _bigStatCard(
                                    '🕐', avgDuration, 'Avg Duration', '/session',
                                    const Color(0xFF000F1A), Colors.lightBlueAccent),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _bigStatCard(
                                    '💥', totalVolume, 'Total Volume', 'kg',
                                    const Color(0xFF1A0000), Colors.redAccent),
                              ),
                            ],
                          ),
                        ],
                      ).animate(delay: 400.ms).fadeIn(duration: 400.ms),
                    ),
                  ),

                  // Personal Records section hidden until data model supports it

                  // ── Recent Activity ────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle('Recent Activity'),
                          const SizedBox(height: 12),
                          if (workouts.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Text('No workouts yet. Start your journey!',
                                    style: TextStyle(color: Colors.white54, fontSize: 13)),
                              ),
                            )
                          else
                            ...workouts.take(3).toList().asMap().entries.map((e) {
                              final i = e.key;
                              final w = e.value;
                              final timeAgo = _getTimeAgo(w.createdAt);
                              final stats = '${w.estimatedDuration} min • ${w.targetMuscles.join(', ')}';
                              return _glassCard(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Center(
                                        child: Text('🏋️',
                                            style: TextStyle(fontSize: 22)),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(w.workoutName,
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold)),
                                          const SizedBox(height: 2),
                                          Text(stats,
                                              style: const TextStyle(
                                                  color: Colors.white38,
                                                  fontSize: 12,
                                                  overflow: TextOverflow.ellipsis)),
                                        ],
                                      ),
                                    ),
                                    Text(timeAgo,
                                        style: const TextStyle(
                                            color: Colors.white30,
                                            fontSize: 11)),
                                  ],
                                ),
                              ).animate(delay: (80 * i).ms).fadeIn(duration: 300.ms);
                            }),
                        ],
                      ).animate(delay: 500.ms).fadeIn(duration: 400.ms),
                    ),
                  ),
                ],
              ),
            ),

            // ── Bottom Nav ─────────────────────────────────────────
            _buildBottomNav(),
          ],
        ),
      ),

    );
  }

  // ──────────────────────────────────────────────────────────────────
  // Helpers
  // ──────────────────────────────────────────────────────────────────
  
  List<double> _getPast7DaysActivity(List<WorkoutEntity> workouts) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    List<double> recent = List.filled(7, 0.0);
    
    for (var w in workouts) {
      final wDate = DateTime(w.createdAt.year, w.createdAt.month, w.createdAt.day);
      final diff = today.difference(wDate).inDays;
      if (diff >= 0 && diff < 7) {
        // diff 0 is today (index 6). diff 6 is 6 days ago (index 0).
        recent[6 - diff] += w.estimatedDuration;
      }
    }
    return recent;
  }
  
  String _getTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 1) return '${diff.inDays} days ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inHours > 0) return '${diff.inHours} hours ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes} mins ago';
    return 'Just now';
  }

  Widget _sectionTitle(String title) {
    return Text(title,
        style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5));
  }

  Widget _iconBtn(IconData icon, String tooltip, VoidCallback onTap) {
    return IconButton(
      icon: Icon(icon, color: Colors.white70),
      tooltip: tooltip,
      onPressed: onTap,
    );
  }

  Widget _statCard(BuildContext context, String emoji, String value,
      String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    fontSize: 18)),
            Text(label,
                style: const TextStyle(color: Colors.white38, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _quickAction(String emoji, String label, Color color,
      VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withOpacity(0.3)),
              boxShadow: [
                BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 12,
                    spreadRadius: -2)
              ],
            ),
            child:
                Center(child: Text(emoji, style: const TextStyle(fontSize: 24))),
          ),
          const SizedBox(height: 6),
          Text(label,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(color: Colors.white54, fontSize: 10, height: 1.3)),
        ],
      ),
    );
  }

  Widget _activityRing(String label, double progress, Color color, String center) {
    return Column(
      children: [
        SizedBox(
          width: 80,
          height: 80,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: CircularProgressIndicator(
                  value: 1,
                  strokeWidth: 8,
                  color: color.withOpacity(0.1),
                ),
              ),
              SizedBox(
                width: 80,
                height: 80,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  color: color,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Text(center,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      height: 1.3)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(label,
            style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }

  Widget _buildLevelBadge() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: AppColors.primary, size: 14),
          const SizedBox(width: 4),
          const Text('WARRIOR', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1)),
          const SizedBox(width: 8),
          Container(
             width: 60, height: 4,
             decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
             child: FractionallySizedBox(
               alignment: Alignment.centerLeft, widthFactor: 0.65,
               child: Container(
                 decoration: BoxDecoration(
                   color: AppColors.primary, 
                   borderRadius: BorderRadius.circular(2),
                   boxShadow: const [BoxShadow(color: AppColors.primary, blurRadius: 4)],
                 ),
               ),
             )
          )
        ],
      ),
    );
  }

  Widget _glassCard({required Widget child, EdgeInsetsGeometry? padding, EdgeInsetsGeometry? margin}) {
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: padding ?? const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _buildVolumeChart(List<double> weeklyData) {
    return Container(
      height: 220,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1426), Color(0xFF0D0B16)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.15),
            blurRadius: 24,
            spreadRadius: -5,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.5),
      ),
      child: Stack(
        children: [
          // Background Glow
          Positioned(
            left: 20, right: 20, top: 40, bottom: 40,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: AppColors.primary.withOpacity(0.15), blurRadius: 60, spreadRadius: 20)
                ]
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
                        int index = val.toInt();
                        if (index < 0 || index > 6) return const SizedBox();
                        final isToday = index == 6;
                        final date = DateTime.now().subtract(Duration(days: 6 - index));
                        final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                        final dayStr = days[date.weekday - 1];
                        return Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(dayStr, 
                            style: TextStyle(
                              color: isToday ? AppColors.primary : Colors.white54, 
                              fontSize: 12, 
                              fontWeight: isToday ? FontWeight.w900 : FontWeight.w600,
                              shadows: isToday ? [Shadow(color: AppColors.primary, blurRadius: 8)] : [],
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
                        '${rod.toY.toInt()} m\n',
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        children: [
                          TextSpan(text: 'Active', style: TextStyle(color: AppColors.primary.withOpacity(0.8), fontSize: 10))
                        ],
                      );
                    },
                  ),
                ),
                barGroups: List.generate(7, (i) => _makeRod(i, weeklyData[i], isToday: i == 6)),
              ),
            ).animate().scaleY(begin: 0, end: 1, duration: 800.ms, curve: Curves.easeOutQuart),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _makeRod(int x, double y, {bool isToday = false}) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          width: 14,
          gradient: LinearGradient(
            colors: isToday 
                ? [AppColors.primary, Colors.lightBlueAccent]
                : [AppColors.primary.withOpacity(0.4), Colors.lightBlueAccent.withOpacity(0.1)],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 7.5,
            color: Colors.white.withOpacity(0.04),
          ),
        ),
      ],
    );
  }

  Widget _bigStatCard(String emoji, String value, String label, String sub,
      Color bg, Color accent) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value,
                  style: TextStyle(
                      color: accent,
                      fontSize: 26,
                      fontWeight: FontWeight.w900)),
              const SizedBox(width: 4),
              if (sub.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(sub,
                      style: const TextStyle(
                          color: Colors.white38, fontSize: 11)),
                ),
            ],
          ),
          Text(label,
              style: const TextStyle(color: Colors.white38, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    // Left items: Home, Progress
    // Center: Start Workout pill
    // Right items: Workouts, Profile
    final leftItems = [
      (Icons.home_rounded, 'Home', 0),
      (Icons.bar_chart_rounded, 'Progress', 1),
    ];
    final rightItems = [
      (Icons.fitness_center_rounded, 'Workouts', 2),
      (Icons.person_rounded, 'Profile', 3),
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0E0E1E),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.07))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Left nav items
              ...leftItems.map((item) {
                final (icon, label, idx) = item;
                final isActive = _selectedIndex == idx;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedIndex = idx);
                    if (idx == 1) context.push('/progress');
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.primary.withOpacity(0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon,
                            color: isActive ? AppColors.primary : Colors.white30,
                            size: 22),
                        const SizedBox(height: 2),
                        Text(label,
                            style: TextStyle(
                                color: isActive ? AppColors.primary : Colors.white30,
                                fontSize: 10,
                                fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
                      ],
                    ),
                  ),
                );
              }),

              // ── Center: Start Workout ──────────────────────
              GestureDetector(
                onTap: () => context.push('/workouts'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF6B00), Color(0xFFFF8C00)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.45),
                        blurRadius: 14,
                        spreadRadius: -2,
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.fitness_center_rounded, color: Colors.white, size: 18),
                      SizedBox(width: 6),
                      Text('Start',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 13)),
                    ],
                  ),
                ),
              ),

              // Right nav items
              ...rightItems.map((item) {
                final (icon, label, idx) = item;
                final isActive = _selectedIndex == idx;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedIndex = idx);
                    if (idx == 2) context.push('/workouts');
                    if (idx == 3) context.push('/profile');
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.primary.withOpacity(0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon,
                            color: isActive ? AppColors.primary : Colors.white30,
                            size: 22),
                        const SizedBox(height: 2),
                        Text(label,
                            style: TextStyle(
                                color: isActive ? AppColors.primary : Colors.white30,
                                fontSize: 10,
                                fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
