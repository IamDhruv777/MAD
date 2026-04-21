import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _featurePageController = PageController();
  int _currentFeature = 0;
  int _currentBg = 0;
  Timer? _bgTimer;
  Timer? _featureTimer;

  // 3 background images cycling every 3-4 seconds
  final List<String> _bgImages = [
    'assets/images/landing_hero.png',
    'assets/images/landing_hero2.png',
    'assets/images/landing_hero3.png',
  ];

  final List<Map<String, String>> _features = [
    {
      'emoji': '🏋️',
      'title': 'Train Smarter',
      'sub': 'Log workouts, track sets & PRs with military precision',
    },
    {
      'emoji': '📈',
      'title': 'See Progress',
      'sub': 'Visual charts & heatmaps — watch yourself transform',
    },
    {
      'emoji': '🎯',
      'title': 'Crush Goals',
      'sub': 'Set targets. Hit them. Then raise the bar.',
    },
  ];

  @override
  void initState() {
    super.initState();
    // Background cycles every 3.5 seconds
    _bgTimer = Timer.periodic(const Duration(milliseconds: 3500), (_) {
      if (!mounted) return;
      setState(() => _currentBg = (_currentBg + 1) % _bgImages.length);
    });
    // Feature carousel cycles every 4 seconds
    _featureTimer = Timer.periodic(const Duration(milliseconds: 4000), (_) {
      if (!mounted) return;
      final next = (_currentFeature + 1) % _features.length;
      _featurePageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      setState(() => _currentFeature = next);
    });
  }

  @override
  void dispose() {
    _bgTimer?.cancel();
    _featureTimer?.cancel();
    _featurePageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Auto-Cycling Background Images ────────────────
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            child: Image.asset(
              _bgImages[_currentBg],
              key: ValueKey(_currentBg),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              alignment: Alignment.topCenter,
            ),
          ),

          // ── Gradient Overlay ──────────────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x330A0A1E),
                  Color(0xBB0A0A1E),
                  Color(0xFF0A0A1E),
                  Color(0xFF0A0A1E),
                ],
                stops: [0, 0.38, 0.62, 1.0],
              ),
            ),
          ),

          // ── Main Content ──────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // Logo badge
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.fitness_center_rounded,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 6),
                      const Text(
                        'GYMPAL',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          letterSpacing: 4,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(duration: 600.ms),
                ),

                const Spacer(flex: 2),

                // ── Feature Pill Carousel ─────────────────
                SizedBox(
                  height: 110,
                  child: PageView.builder(
                    controller: _featurePageController,
                    itemCount: _features.length,
                    onPageChanged: (i) =>
                        setState(() => _currentFeature = i),
                    itemBuilder: (context, i) {
                      final f = _features[i];
                      return Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 40),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${f['emoji']}  ${f['title']}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              f['sub']!,
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 14,
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ).animate().fadeIn(delay: 200.ms),

                const SizedBox(height: 14),

                // Feature dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _features.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: _currentFeature == i ? 24 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: _currentFeature == i
                            ? AppColors.primary
                            : Colors.white30,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ── Headline ──────────────────────────────
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    'Your Body.\nYour Rules.\nYour Results.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ).animate(delay: 400.ms).fadeIn(duration: 800.ms).slideY(begin: 0.2, end: 0),

                const SizedBox(height: 12),

                const Text(
                  'The only fitness app that grows\nwith your ambition.',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 16,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ).animate(delay: 600.ms).fadeIn(duration: 600.ms),

                const SizedBox(height: 16),

                // ── CTAs ─────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () => context.push('/register'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 12,
                            shadowColor:
                                AppColors.primary.withOpacity(0.5),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Get Started — It\'s Free',
                                  style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold)),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 20),
                            ],
                          ),
                        ),
                      ).animate(delay: 800.ms).fadeIn(duration: 500.ms).slideY(begin: 0.4, end: 0),

                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          onPressed: () => context.push('/login'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(
                                color: Colors.white38, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'I Already Have an Account',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ).animate(delay: 950.ms).fadeIn(duration: 500.ms).slideY(begin: 0.4, end: 0),

                      const SizedBox(height: 18),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.lock_outlined,
                              color: Colors.white30, size: 13),
                          const SizedBox(width: 4),
                          const Text(
                            'No credit card required  •  Cancel anytime',
                            style:
                                TextStyle(color: Colors.white30, fontSize: 11),
                          ),
                        ],
                      ).animate(delay: 1100.ms).fadeIn(duration: 400.ms),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
