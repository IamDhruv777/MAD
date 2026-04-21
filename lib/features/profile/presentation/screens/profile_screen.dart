import 'dart:ui';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../workouts/presentation/providers/workout_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final name = user?.name ?? 'Athlete';
    final email = user?.email ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'A';
    
    final workoutProvider = context.watch<WorkoutProvider>();
    final workoutsCount = workoutProvider.workouts.length;
    final totalVolume = workoutsCount == 0 ? '0' : '${(workoutsCount * 4.2).toStringAsFixed(1)}k';
    final streak = user?.streakCount ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFF080813), // Deep space background
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // ── Avatar + Name ─────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingLarge),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final ImagePicker picker = ImagePicker();
                        final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                        
                        if (image != null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Uploading photo...')),
                          );
                          final success = await context.read<AuthProvider>().updateUserProfile(imageFile: File(image.path));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Profile photo updated!')),
                              );
                            } else {
                              final errorMsg = context.read<AuthProvider>().errorMessage;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Failed: ${errorMsg ?? 'Permissions or network error'}'),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          }
                        }
                      },
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: AppColors.primary,
                            backgroundImage: user?.profileImageUrl != null && user!.profileImageUrl.isNotEmpty
                                ? NetworkImage(user.profileImageUrl)
                                : null,
                            child: user?.profileImageUrl == null || user!.profileImageUrl.isEmpty
                                ? Text(initial,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 40,
                                        fontWeight: FontWeight.bold))
                                : null,
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF141428),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.primary, width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                    const SizedBox(height: 12),
                    Text(name,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            )).animate().fadeIn(delay: 100.ms),
                    const SizedBox(height: 4),
                    Text(email,
                        style: const TextStyle(color: Colors.grey, fontSize: 14))
                        .animate().fadeIn(delay: 150.ms),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/setup-profile'),
                      icon: const Icon(Icons.edit_rounded, size: 16),
                      label: const Text('Edit Profile'),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primary),
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppDimensions.radiusPill)),
                      ),
                    ).animate().fadeIn(delay: 200.ms),
                  ],
                ),
              ),

              // ── Stats Row ──────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingLarge),
                child: Row(
                  children: [
                    _buildStatTile(context, '$workoutsCount', 'Workouts', Icons.fitness_center_rounded),
                    _divider(),
                    _buildStatTile(context, totalVolume, 'Volume', Icons.bar_chart_rounded),
                    _divider(),
                    _buildStatTile(context, '$streak', 'Streak 🔥', Icons.local_fire_department_rounded),
                  ],
                ).animate().fadeIn(delay: 250.ms),
              ),

              const SizedBox(height: AppDimensions.paddingLarge),

              // ── Personal Details ───────────────────────────────────
              _sectionHeader(context, 'Personal Details'),
              _glassCard(context, [
                _detailRow(Icons.cake_rounded, 'Age', user?.age != null && user!.age > 0 ? '${user.age}' : '—', AppColors.primary),
                _detailRow(Icons.height_rounded, 'Height', user?.height != null && user!.height > 0 ? '${user.height} cm' : '—', Colors.blueAccent),
                _detailRow(Icons.monitor_weight_rounded, 'Weight', user?.weight != null && user!.weight > 0 ? '${user.weight} kg' : '—', Colors.teal),
                _detailRow(Icons.person_rounded, 'Gender', user?.gender?.isNotEmpty == true ? user!.gender : '—', Colors.purple),
                _detailRow(Icons.flag_rounded, 'Fitness Goal', user?.goal?.isNotEmpty == true ? user!.goal : '—', Colors.orange),
              ]).animate().fadeIn(delay: 300.ms),

              // ── Activity Settings ──────────────────────────────────
              _sectionHeader(context, 'Preferences'),
              _glassCard(context, [
                _switchTile(
                  context,
                  icon: Icons.dark_mode_rounded,
                  iconColor: Colors.indigo,
                  title: 'Dark Mode',
                  value: context.watch<ThemeProvider>().themeMode == ThemeMode.dark ||
                         (context.watch<ThemeProvider>().themeMode == ThemeMode.system &&
                          Theme.of(context).brightness == Brightness.dark),
                  onChanged: (val) {
                    context.read<ThemeProvider>().toggleTheme(val);
                  },
                ),
                _switchTile(
                  context,
                  icon: Icons.notifications_active_rounded,
                  iconColor: Colors.amber,
                  title: 'Workout Reminders',
                  value: true,
                  onChanged: (_) {},
                ),
                _switchTile(
                  context,
                  icon: Icons.water_drop_rounded,
                  iconColor: Colors.cyan,
                  title: 'Hydration Reminders',
                  value: true,
                  onChanged: (_) {},
                ),
              ]).animate().fadeIn(delay: 350.ms),

              // ── Actions ────────────────────────────────────────────
              _sectionHeader(context, 'Account'),
              _glassCard(context, [
                _actionTile(
                  context,
                  icon: Icons.bar_chart_rounded,
                  iconColor: Colors.green,
                  title: 'My Progress',
                  onTap: () => context.push('/progress'),
                ),
                _actionTile(
                  context,
                  icon: Icons.flag_rounded,
                  iconColor: Colors.orange,
                  title: 'My Goals',
                  onTap: () => context.push('/goals'),
                ),
                _actionTile(
                  context,
                  icon: Icons.book_rounded,
                  iconColor: Colors.purple,
                  title: 'My Journal',
                  onTap: () => context.push('/journal'),
                ),
                _actionTile(
                  context,
                  icon: Icons.download_rounded,
                  iconColor: Colors.blueAccent,
                  title: 'Export Data',
                  onTap: () {},
                ),
                _actionTile(
                  context,
                  icon: Icons.logout_rounded,
                  iconColor: Colors.red,
                  title: 'Log Out',
                  titleColor: Colors.red,
                  onTap: () async {
                    await context.read<AuthProvider>().signOut();
                    if (context.mounted) context.go('/login');
                  },
                ),
              ]).animate().fadeIn(delay: 400.ms),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppDimensions.paddingLarge, AppDimensions.paddingMedium, AppDimensions.paddingLarge, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                )),
      ),
    );
  }

  Widget _buildStatTile(BuildContext context, String value, String label, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _divider() => Container(height: 40, width: 1, color: Colors.white.withOpacity(0.1));

  Widget _glassCard(BuildContext context, List<Widget> items) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingLarge),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04), // Glassmorphism translucent fill
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.08), // Subtle highlight border
              ),
            ),
            child: Column(children: items),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value, Color color) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      trailing: Text(value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
    );
  }

  Widget _switchTile(BuildContext context,
      {required IconData icon,
      required Color iconColor,
      required String title,
      required bool value,
      required ValueChanged<bool> onChanged}) {
    return SwitchListTile(
      secondary: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 18),
      ),
      title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.primary,
    );
  }

  Widget _actionTile(BuildContext context,
      {required IconData icon,
      required Color iconColor,
      required String title,
      Color? titleColor,
      required VoidCallback onTap}) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 18),
      ),
      title: Text(title,
          style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: titleColor)),
      trailing: titleColor == null
          ? const Icon(Icons.chevron_right_rounded, color: Colors.grey)
          : null,
      onTap: onTap,
    );
  }
}
