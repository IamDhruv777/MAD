import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/mock_exercises.dart';

class ExerciseListScreen extends StatefulWidget {
  const ExerciseListScreen({super.key});

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  final List<String> _muscleGroups = ['All', 'Chest', 'Back', 'Legs', 'Shoulders', 'Arms', 'Core'];
  String _selectedGroup = 'All';

  @override
  Widget build(BuildContext context) {
    final filteredExercises = _selectedGroup == 'All' 
        ? exerciseDb.values.toList()
        : exerciseDb.values.where((e) => e.primaryMuscle.toLowerCase().contains(_selectedGroup.toLowerCase()) || 
                                           e.secondaryMuscles.any((s) => s.toLowerCase().contains(_selectedGroup.toLowerCase()))).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise Library'),
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingLarge),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search exercises...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                ),
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingLarge),
                itemCount: _muscleGroups.length,
                itemBuilder: (context, index) {
                  final group = _muscleGroups[index];
                  final isSelected = _selectedGroup == group;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(group),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedGroup = group);
                        }
                      },
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : null,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                itemCount: filteredExercises.length,
                separatorBuilder: (context, index) => const SizedBox(height: AppDimensions.paddingMedium),
                itemBuilder: (context, index) {
                  final ex = filteredExercises[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                      ),
                      child: Center(
                        child: Text(ex.emoji, style: const TextStyle(fontSize: 24)),
                      ),
                    ),
                    title: Text(ex.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${ex.primaryMuscle} • ${ex.difficulty}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      context.push('/exercises/${ex.id}');
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
