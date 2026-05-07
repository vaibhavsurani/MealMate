/// ============================================================================
/// MealMate - Food Entry Screen
/// Form to select food from DB or enter custom food with quantity validation
/// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/helpers.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/food_item.dart';
import '../../providers/app_providers.dart';

class FoodEntryScreen extends ConsumerStatefulWidget {
  final DateTime date;
  final String mealType;

  const FoodEntryScreen({
    super.key,
    required this.date,
    required this.mealType,
  });

  @override
  ConsumerState<FoodEntryScreen> createState() => _FoodEntryScreenState();
}

class _FoodEntryScreenState extends ConsumerState<FoodEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();
  final _customNameController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _customCalController = TextEditingController();
  final _customProteinController = TextEditingController();
  final _customCarbsController = TextEditingController();
  final _customFatsController = TextEditingController();

  late String _selectedMealType;
  List<FoodItem> _selectedFoods = [];
  bool _isCustomEntry = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedMealType = widget.mealType;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _customNameController.dispose();
    _quantityController.dispose();
    _customCalController.dispose();
    _customProteinController.dispose();
    _customCarbsController.dispose();
    _customFatsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Food'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Date & Meal Type Info ──
              _buildInfoBar(),
              const SizedBox(height: 20),

              // ── Meal Type Selector ──
              const Text('Meal Type',
                  style: TextStyle(
                      fontSize: 13, color: AppTheme.textMuted,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              _buildMealTypeChips(),
              const SizedBox(height: 20),

              // ── Toggle: DB Food vs Custom ──
              _buildToggle(),
              const SizedBox(height: 16),

              // ── Food Selection or Custom Input ──
              if (!_isCustomEntry) ...[
                _buildFoodSearch(),
                if (_selectedFoods.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildSelectedFoodCard(),
                ],
              ] else ...[
                _buildCustomFoodForm(),
              ],

              const SizedBox(height: 16),

              // ── Quantity ──
              _buildQuantityField(),
              const SizedBox(height: 8),

              // ── Calculated Nutrition Preview ──
              if (_selectedFoods.isNotEmpty || _isCustomEntry)
                _buildNutritionPreview(),

              const SizedBox(height: 24),

              // ── Submit Button ──
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _submitEntry,
                  child: const Text('Add to Meal Log'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBar() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today_rounded,
              color: AppTheme.primaryBlue, size: 20),
          const SizedBox(width: 10),
          Text(
            AppHelpers.formatDateLong(widget.date),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildMealTypeChips() {
    return Wrap(
      spacing: 8,
      children: AppConstants.mealTypes.map((type) {
        final isSelected = _selectedMealType == type;
        final color = AppTheme.mealColors[type] ?? AppTheme.primaryBlue;
        return ChoiceChip(
          label: Text(type),
          selected: isSelected,
          onSelected: (selected) {
            if (selected) setState(() => _selectedMealType = type);
          },
          selectedColor: color.withOpacity(0.25),
          labelStyle: TextStyle(
            color: isSelected ? color : AppTheme.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
          avatar: Icon(
            AppTheme.mealIcons[type],
            size: 16,
            color: isSelected ? color : AppTheme.textMuted,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildToggle() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _isCustomEntry = false),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: !_isCustomEntry
                      ? AppTheme.primaryBlue.withOpacity(0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    'From Database',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: !_isCustomEntry
                          ? AppTheme.primaryBlue
                          : AppTheme.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() {
                _isCustomEntry = true;
                _selectedFoods.clear();
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _isCustomEntry
                      ? AppTheme.primaryBlue.withOpacity(0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    'Custom Entry',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _isCustomEntry
                          ? AppTheme.primaryBlue
                          : AppTheme.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodSearch() {
    final foodItemsAsync = ref.watch(filteredFoodItemsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search food items...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                      ref.read(foodSearchQueryProvider.notifier).setQuery('');
                    },
                  )
                : null,
          ),
          onChanged: (value) {
            setState(() => _searchQuery = value);
            ref.read(foodSearchQueryProvider.notifier).setQuery(value);
          },
        ),
        const SizedBox(height: 8),
        foodItemsAsync.when(
          data: (items) {
            if (items.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Text('No food items found',
                    style: TextStyle(color: AppTheme.textMuted)),
              );
            }
            return Container(
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: AppTheme.surfaceCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isSelected = _selectedFoods.any((f) => f.id == item.id);
                  return ListTile(
                    dense: true,
                    selected: isSelected,
                    selectedTileColor:
                        AppTheme.primaryBlue.withOpacity(0.1),
                    title: Text(item.name,
                        style: const TextStyle(fontSize: 14)),
                    subtitle: Text(
                      '${AppHelpers.formatCalories(item.defaultCalories)} kcal · P: ${AppHelpers.formatGrams(item.defaultProtein)} · C: ${AppHelpers.formatGrams(item.defaultCarbs)} · F: ${AppHelpers.formatGrams(item.defaultFats)}',
                      style: TextStyle(
                          fontSize: 11, color: AppTheme.textMuted),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle_rounded,
                            color: AppTheme.primaryBlue, size: 20)
                        : null,
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedFoods.removeWhere((f) => f.id == item.id);
                        } else {
                          _selectedFoods.add(item);
                        }
                      });
                    },
                  );
                },
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
        ),
      ],
    );
  }

  Widget _buildSelectedFoodCard() {
    if (_selectedFoods.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.3)),
      ),
      child: Column(
        children: _selectedFoods.map((food) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: AppTheme.primaryBlue, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(food.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                IconButton(
                  onPressed: () => setState(() => _selectedFoods.remove(food)),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCustomFoodForm() {
    return Column(
      children: [
        TextFormField(
          controller: _customNameController,
          decoration: const InputDecoration(
            labelText: 'Food Name',
            hintText: 'e.g. Grilled Chicken Salad',
          ),
          validator: (v) => AppHelpers.validateNotEmpty(v, 'Food name'),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _customCalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Calories',
                  hintText: '0',
                ),
                validator: (v) =>
                    AppHelpers.validatePositiveNumber(v, 'Calories'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                controller: _customProteinController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Protein (g)',
                  hintText: '0',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _customCarbsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Carbs (g)',
                  hintText: '0',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                controller: _customFatsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Fats (g)',
                  hintText: '0',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuantityField() {
    return TextFormField(
      controller: _quantityController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Quantity / Servings',
        hintText: '1',
        prefixIcon: Icon(Icons.numbers_rounded),
      ),
      validator: (v) => AppHelpers.validatePositiveNumber(v, 'Quantity'),
    );
  }

  Widget _buildNutritionPreview() {
    final qty = double.tryParse(_quantityController.text) ?? 1;
    double cal = 0, pro = 0, car = 0, fat = 0;

    if (_selectedFoods.isNotEmpty) {
      for (final food in _selectedFoods) {
        cal += food.defaultCalories * qty;
        pro += food.defaultProtein * qty;
        car += food.defaultCarbs * qty;
        fat += food.defaultFats * qty;
      }
    } else if (_isCustomEntry) {
      cal = (double.tryParse(_customCalController.text) ?? 0) * qty;
      pro = (double.tryParse(_customProteinController.text) ?? 0) * qty;
      car = (double.tryParse(_customCarbsController.text) ?? 0) * qty;
      fat = (double.tryParse(_customFatsController.text) ?? 0) * qty;
    }

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Nutrition Preview',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textMuted)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _previewItem('Calories', AppHelpers.formatCalories(cal),
                  'kcal', AppTheme.calorieColor),
              _previewItem('Protein', AppHelpers.formatCalories(pro),
                  'g', AppTheme.proteinColor),
              _previewItem('Carbs', AppHelpers.formatCalories(car),
                  'g', AppTheme.carbsColor),
              _previewItem('Fats', AppHelpers.formatCalories(fat),
                  'g', AppTheme.fatsColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _previewItem(String label, String value, String unit, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w700, color: color)),
        Text('$label ($unit)',
            style:
                const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
      ],
    );
  }

  void _submitEntry() {
    // Validate form
    if (!_isCustomEntry && _selectedFoods.isEmpty) {
      AppHelpers.showErrorSnackBar(context, 'Please select at least one food item');
      return;
    }
    if (_isCustomEntry && !_formKey.currentState!.validate()) return;
    if (!_isCustomEntry && _formKey.currentState != null) {
      // Validate quantity only
      final qtyValidation = AppHelpers.validatePositiveNumber(
          _quantityController.text, 'Quantity');
      if (qtyValidation != null) {
        AppHelpers.showErrorSnackBar(context, qtyValidation);
        return;
      }
    }

    final qty = double.tryParse(_quantityController.text) ?? 1;
    if (qty <= 0) {
      AppHelpers.showErrorSnackBar(context, 'Quantity must be greater than 0');
      return;
    }

    final dateStr = AppHelpers.formatDateForDb(widget.date);
    final notifier = ref.read(mealEntryNotifierProvider.notifier);

    if (_selectedFoods.isNotEmpty) {
      for (final food in _selectedFoods) {
        notifier.addMealEntry(
          mealType: _selectedMealType,
          date: dateStr,
          foodItemId: food.id,
          customName: food.name,
          quantity: qty,
          totalCalories: food.defaultCalories * qty,
          totalProtein: food.defaultProtein * qty,
          totalCarbs: food.defaultCarbs * qty,
          totalFats: food.defaultFats * qty,
        );
      }
    } else {
      double cal = (double.tryParse(_customCalController.text) ?? 0) * qty;
      double pro = (double.tryParse(_customProteinController.text) ?? 0) * qty;
      double car = (double.tryParse(_customCarbsController.text) ?? 0) * qty;
      double fat = (double.tryParse(_customFatsController.text) ?? 0) * qty;
      String customName = _customNameController.text.trim();

      notifier.addMealEntry(
        mealType: _selectedMealType,
        date: dateStr,
        foodItemId: null,
        customName: customName,
        quantity: qty,
        totalCalories: cal,
        totalProtein: pro,
        totalCarbs: car,
        totalFats: fat,
      );
    }

    AppHelpers.showSuccessSnackBar(context, 'Meal entries added successfully!');
    Navigator.pop(context);
  }
}
