import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/constants/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(milliseconds: 3200));
    if (!mounted) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      context.go('/dashboard');
    } else {
      context.go('/landing');
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Cinematic Hero Background ─────────────────
          Image.asset(
            'assets/images/splash_hero.png',
            fit: BoxFit.cover,
          ),

          // ── Dark Gradient Overlay ─────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xBB0A0A1E),
                  Color(0x550A0A1E),
                  Color(0xDD0A0A1E),
                  Color(0xFF0A0A1E),
                ],
                stops: [0, 0.3, 0.7, 1.0],
              ),
            ),
          ),

          // ── Animated Orange Glow ──────────────────────
          Positioned(
            top: 120,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (_, __) => Container(
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(
                          0.15 + 0.1 * _pulseController.value),
                      blurRadius: 150,
                      spreadRadius: 80,
                    )
                  ],
                ),
              ),
            ),
          ),

          // ── Content ───────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 2),

                // Logo + Name
                Column(
                  children: [
                    // Dumbbell Icon
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDark],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.6),
                            blurRadius: 30,
                            spreadRadius: 2,
                          )
                        ],
                      ),
                      child: const Icon(
                        Icons.fitness_center_rounded,
                        color: Colors.white,
                        size: 50,
                      ),
                    )
                        .animate()
                        .scale(
                            begin: const Offset(0, 0),
                            end: const Offset(1, 1),
                            duration: 700.ms,
                            curve: Curves.easeOutBack)
                        .fadeIn(duration: 500.ms),

                    const SizedBox(height: 24),

                    // App Name
                    const Text(
                      'GYMPAL',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 10,
                      ),
                    )
                        .animate(delay: 300.ms)
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),

                    const SizedBox(height: 8),

                    // Tagline
                    const Text(
                      'FORGE YOUR LEGACY',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 6,
                      ),
                    )
                        .animate(delay: 500.ms)
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: 0.5, end: 0),
                  ],
                ),

                const Spacer(flex: 2),

                // Motivational Phrase
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    children: [
                      const Text(
                        '"The pain you feel today\nwill be the strength\nyou feel tomorrow."',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          height: 1.6,
                        ),
                      )
                          .animate(delay: 800.ms)
                          .fadeIn(duration: 800.ms)
                          .slideY(begin: 0.3, end: 0),
                      const SizedBox(height: 8),
                      const Text(
                        '— Arnold Schwarzenegger',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ).animate(delay: 1100.ms).fadeIn(duration: 600.ms),
                    ],
                  ),
                ),

                // Loading Dots removed as per user request

                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
