import 'package:flutter/material.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:percent_indicator/percent_indicator.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Goals'),
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          itemCount: 2,
          separatorBuilder: (context, index) => const SizedBox(height: AppDimensions.paddingMedium),
          itemBuilder: (context, index) {
            return _buildGoalCard(context, index);
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('Add Goal'),
      ),
    );
  }

  Widget _buildGoalCard(BuildContext context, int index) {
    final titles = ['Bench Press 100kg', 'Lose 5kg'];
    final progress = [0.8, 0.4];
    final progressText = ['80 / 100 kg', '2 / 5 kg'];
    
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).brightness == Brightness.dark ? Colors.black12 : Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                titles[index],
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
            ],
          ),
          const SizedBox(height: 10),
          LinearPercentIndicator(
            lineHeight: 14.0,
            percent: progress[index],
            backgroundColor: AppColors.secondary.withOpacity(0.2),
            progressColor: AppColors.primary,
            barRadius: const Radius.circular(7),
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              progressText[index],
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          )
        ],
      ),
    );
  }
}
