import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class SetupProfileScreen extends StatefulWidget {
  const SetupProfileScreen({super.key});

  @override
  State<SetupProfileScreen> createState() => _SetupProfileScreenState();
}

class _SetupProfileScreenState extends State<SetupProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  String _selectedGender = 'Male';
  String _selectedGoal = 'Build Muscle';
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill existing data
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _nameController.text = user.name;
      _ageController.text = user.age > 0 ? user.age.toString() : '';
      _heightController.text = user.height > 0 ? user.height.toString() : '';
      _weightController.text = user.weight > 0 ? user.weight.toString() : '';
      if (user.gender.isNotEmpty) _selectedGender = user.gender;
      if (user.goal.isNotEmpty) _selectedGoal = user.goal;
    }
  }

  void _saveProfile() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      
      final authProvider = context.read<AuthProvider>();
      await authProvider.updateUserProfile(
        name: _nameController.text,
        age: int.tryParse(_ageController.text),
        height: double.tryParse(_heightController.text),
        weight: double.tryParse(_weightController.text),
        gender: _selectedGender,
        goal: _selectedGoal,
      );
      
      if (mounted) {
        setState(() => _isLoading = false);
        if (authProvider.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${authProvider.errorMessage}')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully!')),
          );
          if (context.canPop()) {
            context.pop(); // Go back to profile screen
          } else {
            context.go('/dashboard'); // Go to dashboard if from registration
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080813), // Deep space background
      appBar: AppBar(
        title: const Text('Complete Your Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: context.canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () => context.pop(),
              )
            : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Tell us about yourself',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  'This helps us personalize your GymPal experience.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                _glassInputFields([
                  TextFormField(
                    controller: _nameController,
                    validator: (v) => v == null || v.isEmpty ? 'Name is required' : null,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    decoration: _glassDecoration('Full Name', Icons.person),
                  ),
                ]),
                const SizedBox(height: AppDimensions.paddingMedium),
                Row(
                  children: [
                    Expanded(
                      child: _glassInputFields([
                        TextFormField(
                          controller: _ageController,
                          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          decoration: _glassDecoration('Age', Icons.cake_outlined),
                        ),
                      ]),
                    ),
                    const SizedBox(width: AppDimensions.paddingMedium),
                    Expanded(
                      child: _glassInputFields([
                        DropdownButtonFormField<String>(
                          value: _selectedGender,
                          dropdownColor: const Color(0xFF141428),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          decoration: _glassDecoration('Gender', Icons.person_outline),
                          items: ['Male', 'Female', 'Other']
                              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                              .toList(),
                          onChanged: (val) => setState(() => _selectedGender = val!),
                        ),
                      ]),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.paddingMedium),
                Row(
                  children: [
                    Expanded(
                      child: _glassInputFields([
                        TextFormField(
                          controller: _heightController,
                          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          decoration: _glassDecoration('Height (cm)', Icons.height),
                        ),
                      ]),
                    ),
                    const SizedBox(width: AppDimensions.paddingMedium),
                    Expanded(
                      child: _glassInputFields([
                        TextFormField(
                          controller: _weightController,
                          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          decoration: _glassDecoration('Weight (kg)', Icons.monitor_weight_outlined),
                        ),
                      ]),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.paddingMedium),
                _glassInputFields([
                  DropdownButtonFormField<String>(
                    value: _selectedGoal,
                    dropdownColor: const Color(0xFF141428),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    decoration: _glassDecoration('Fitness Goal', Icons.flag_outlined),
                    items: ['Build Muscle', 'Lose Fat', 'Maintain Weight', 'Increase Endurance']
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedGoal = val!),
                  ),
                ]),
                const SizedBox(height: 40),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 8,
                      shadowColor: AppColors.primary.withOpacity(0.5),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                          )
                        : const Text('Save Profile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ).animate().slideY(begin: 0.5, curve: Curves.easeOutCubic, duration: 400.ms),
              ],
            ),
          ).animate().fadeIn(duration: 600.ms),
        ),
      ),
    );
  }

  Widget _glassInputFields(List<Widget> children) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Column(children: children),
        ),
      ),
    );
  }

  InputDecoration _glassDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey[400]),
      prefixIcon: Icon(icon, color: AppColors.primary),
      border: InputBorder.none,
      focusedBorder: InputBorder.none,
      enabledBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}
