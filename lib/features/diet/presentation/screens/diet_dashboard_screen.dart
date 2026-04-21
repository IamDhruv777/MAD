import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/diet_provider.dart';
import '../widgets/calorie_summary_ring.dart';
import '../widgets/meal_log_card.dart';
import '../widgets/animated_water_tracker.dart';
import '../../data/datasources/mock_food_database.dart';
import '../../data/models/food_item_model.dart';
import 'dart:ui';

class DietDashboardScreen extends StatelessWidget {
  const DietDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'DIET',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              // Future: Date picker implementation
            },
          ),
        ],
      ),
      body: Consumer<DietProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.todayLog == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final log = provider.todayLog;
          
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Calorie Summary Ring
                      CalorieSummaryRing(
                        consumed: log?.caloriesConsumed ?? 0,
                        target: log?.calorieGoal ?? 2000,
                        proteinProgress: log != null && log.proteinGoal > 0 ? log.proteinConsumed / log.proteinGoal : 0.0,
                        carbsProgress: log != null && log.carbsGoal > 0 ? log.carbsConsumed / log.carbsGoal : 0.0,
                        fatsProgress: log != null && log.fatsGoal > 0 ? log.fatsConsumed / log.fatsGoal : 0.0,
                      )
                      .animate()
                      .fadeIn(duration: 600.ms, curve: Curves.easeOut)
                      .slideY(begin: 0.1, curve: Curves.easeOut),
                      
                      const SizedBox(height: 32),
                      
                      // Meal Log Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Meal Log',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '4 Sessions Today',
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ).animate().fadeIn(delay: 200.ms),
                      const SizedBox(height: 20),
                      
                      // Meals
                      Column(
                        children: [
                          MealLogCard(
                            title: 'Breakfast',
                            time: '08:00 AM',
                            calories: log?.breakfastCalories ?? 0,
                            icon: Icons.light_mode,
                            borderColor: Colors.orange,
                            onAddFood: () => _showAddFoodModal(context, provider, 'Breakfast'),
                          ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.1),
                          MealLogCard(
                            title: 'Lunch',
                            time: '01:00 PM',
                            calories: log?.lunchCalories ?? 0,
                            icon: Icons.sunny,
                            borderColor: Colors.yellow.shade700,
                            onAddFood: () => _showAddFoodModal(context, provider, 'Lunch'),
                          ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.1),
                          MealLogCard(
                            title: 'Dinner',
                            time: '07:30 PM',
                            calories: log?.dinnerCalories ?? 0,
                            icon: Icons.dark_mode,
                            borderColor: Colors.deepPurpleAccent,
                            onAddFood: () => _showAddFoodModal(context, provider, 'Dinner'),
                          ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.1),
                          MealLogCard(
                            title: 'Snacks',
                            time: 'Anytime',
                            calories: log?.snacksCalories ?? 0,
                            icon: Icons.cookie,
                            borderColor: Colors.pinkAccent,
                            onAddFood: () => _showAddFoodModal(context, provider, 'Snacks'),
                          ).animate().fadeIn(delay: 600.ms).slideX(begin: 0.1),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Water Tracker
                      const AnimatedWaterTracker()
                        .animate()
                        .fadeIn(delay: 700.ms, duration: 600.ms)
                        .slideY(begin: 0.1),
                        
                      const SizedBox(height: 100), // Bottom padding for FAB and NavBar
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Barcode scanner implementation
          ScaffoldMessenger.of(context).showSnackBar(
             const SnackBar(content: Text('Barcode scanner coming soon!'))
          );
        },
        backgroundColor: theme.colorScheme.primary,
        child: const Icon(Icons.barcode_reader, color: Colors.white),
      ).animate().scale(delay: 800.ms, duration: 500.ms, curve: Curves.elasticOut),
    );
  }

  void _showAddFoodModal(BuildContext context, DietProvider provider, String mealType) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.9,
        child: _AddFoodModal(mealType: mealType, provider: provider),
      ),
    );
  }
}

class _AddFoodModal extends StatefulWidget {
  final String mealType;
  final DietProvider provider;

  const _AddFoodModal({required this.mealType, required this.provider});

  @override
  State<_AddFoodModal> createState() => _AddFoodModalState();
}

class _AddFoodModalState extends State<_AddFoodModal> {
  final _caloriesCtrl = TextEditingController();
  final _proteinCtrl = TextEditingController();
  final _carbsCtrl = TextEditingController();
  final _fatsCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  String _searchQuery = '';
  FoodItemModel? _selectedFood;
  bool _isBuffering = false;
  bool _showForm = false;

  List<FoodItemModel> get _filteredFoods {
    var list = MockFoodDatabase.foods;
    if (_searchQuery.isNotEmpty) {
      list = list
          .where((f) => f.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    } else {
      // Sort to prioritize items of the selected meal type
      list = List.from(list);
      list.sort((a, b) {
        if (a.defaultMealType == widget.mealType && b.defaultMealType != widget.mealType) return -1;
        if (a.defaultMealType != widget.mealType && b.defaultMealType == widget.mealType) return 1;
        return 0;
      });
    }
    return list;
  }

  void _onFoodTapped(FoodItemModel food) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Add ${food.name}', style: const TextStyle(color: Colors.white)),
        content: const Text(
          'How would you like to enter macros?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _setupForm(food, autoFill: false);
            },
            child: const Text('Manual Entry', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _setupForm(food, autoFill: true);
            },
            child: const Text('Auto-Fill (Magic) ✨', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _setupForm(FoodItemModel food, {required bool autoFill}) async {
    setState(() {
      _selectedFood = food;
      _showForm = true;
    });

    if (autoFill) {
      setState(() => _isBuffering = true);
      await Future.delayed(const Duration(milliseconds: 1200)); // The "Magic" buffer
      if (!mounted) return;
      _caloriesCtrl.text = food.calories.toString();
      _proteinCtrl.text = food.protein.toString();
      _carbsCtrl.text = food.carbs.toString();
      _fatsCtrl.text = food.fats.toString();
      setState(() => _isBuffering = false);
    } else {
      _caloriesCtrl.clear();
      _proteinCtrl.clear();
      _carbsCtrl.clear();
      _fatsCtrl.clear();
    }
  }

  Future<void> _submitFood() async {
    final calories = int.tryParse(_caloriesCtrl.text) ?? 0;
    if (calories == 0) return;
    
    final protein = int.tryParse(_proteinCtrl.text) ?? 0;
    final carbs = int.tryParse(_carbsCtrl.text) ?? 0;
    final fats = int.tryParse(_fatsCtrl.text) ?? 0;

    await widget.provider.addMealFood(
      mealType: widget.mealType, 
      calories: calories,
      protein: protein,
      carbs: carbs,
      fats: fats,
    );
    
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: _showForm ? _buildMacroForm(theme) : _buildFoodList(theme),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodList(ThemeData theme) {
    final foods = _filteredFoods;
    return Column(
      key: const ValueKey('FoodList'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'What did you have for\n${widget.mealType}?',
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const Text('🍔', style: TextStyle(fontSize: 32)),
            ],
          ),
        ),
        
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: 'Search 50+ foods...',
              prefixIcon: const Icon(Icons.search, color: Colors.white54),
              filled: true,
              fillColor: Colors.white.withOpacity(0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            itemCount: foods.length,
            itemBuilder: (context, index) {
              final food = foods[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _onFoodTapped(food),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.04),
                          border: Border.all(color: Colors.white.withOpacity(0.08)),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                food.imageUrl,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 60, height: 60, color: Colors.grey.shade800,
                                  child: const Icon(Icons.fastfood, color: Colors.white38),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    food.name,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${food.calories} kcal • ${food.protein}g protein',
                                    style: const TextStyle(color: Colors.white54, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.add, color: theme.colorScheme.primary, size: 20),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: (40 * index).ms, duration: 300.ms).slideX(begin: 0.1);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMacroForm(ThemeData theme) {
    return Padding(
      key: const ValueKey('MacroForm'),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => setState(() {
                  _showForm = false;
                  _selectedFood = null;
                }),
              ),
              Expanded(
                child: Text(
                  _selectedFood!.name,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 48), // balance icon button
            ],
          ),
          const SizedBox(height: 32),
          
          if (_isBuffering)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 24),
                    const Text('Calculating macros...', style: TextStyle(color: Colors.white70)),
                  ],
                ).animate().fadeIn(duration: 400.ms),
              ),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _caloriesCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Calories (kcal)', prefixIcon: Icon(Icons.local_fire_department, color: Colors.orange)),
                    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _proteinCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Protein (g)'))),
                        const SizedBox(width: 16),
                        Expanded(child: TextField(controller: _carbsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Carbs (g)'))),
                        const SizedBox(width: 16),
                        Expanded(child: TextField(controller: _fatsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Fats (g)'))),
                      ],
                    ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.1),
                    const SizedBox(height: 48),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: _submitFood,
                      child: const Text('LOG FOOD', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    ).animate().fadeIn(delay: 200.ms, duration: 400.ms).scale(duration: 400.ms),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
