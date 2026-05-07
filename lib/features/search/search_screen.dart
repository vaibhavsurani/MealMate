/// ============================================================================
/// MealMate - Search & Filter Screen
/// Search food dictionary and past logged meals with filter chips
/// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/helpers.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/food_item.dart';
import '../../data/models/meal_entry.dart';
import '../../providers/app_providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  String _query = '';
  String? _selectedMealTypeFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Search',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Search Bar ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextFormField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search foods or logged meals...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                            ref.read(foodSearchQueryProvider.notifier).setQuery(
                                '');
                            ref.read(mealSearchQueryProvider.notifier).setQuery(
                                '');
                          },
                        )
                      : null,
                ),
                onChanged: (value) {
                  setState(() => _query = value);
                  ref.read(foodSearchQueryProvider.notifier).setQuery(value);
                  ref.read(mealSearchQueryProvider.notifier).setQuery(value);
                },
              ),
            ),
            const SizedBox(height: 12),

            // ── Tab Bar ──
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: AppTheme.primaryBlue,
                unselectedLabelColor: AppTheme.textMuted,
                labelStyle: const TextStyle(fontWeight: FontWeight.w600),
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(text: 'Food Database'),
                  Tab(text: 'My Logged Meals'),
                ],
              ),
            ),

            // ── Filter Chips (for logged meals tab) ──
            const SizedBox(height: 8),
            _buildFilterChips(),
            const SizedBox(height: 4),

            // ── Results ──
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildFoodDatabaseResults(),
                  _buildLoggedMealsResults(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          FilterChip(
            label: const Text('All'),
            selected: _selectedMealTypeFilter == null,
            onSelected: (_) {
              setState(() => _selectedMealTypeFilter = null);
            },
            selectedColor: AppTheme.primaryBlue.withOpacity(0.2),
          ),
          const SizedBox(width: 8),
          ...AppConstants.mealTypes.map((type) {
            final isSelected = _selectedMealTypeFilter == type;
            final color = AppTheme.mealColors[type] ?? AppTheme.primaryBlue;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(type),
                selected: isSelected,
                onSelected: (_) {
                  setState(() {
                    _selectedMealTypeFilter = isSelected ? null : type;
                  });
                },
                selectedColor: color.withOpacity(0.2),
                avatar: Icon(AppTheme.mealIcons[type],
                    size: 14,
                    color: isSelected ? color : AppTheme.textMuted),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFoodDatabaseResults() {
    final foodsAsync = ref.watch(filteredFoodItemsProvider);

    return foodsAsync.when(
      data: (foods) {
        if (_query.isEmpty) {
          return _buildEmptyState('Start typing to search foods');
        }
        if (foods.isEmpty) {
          return _buildEmptyState('No foods found for "$_query"');
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: foods.length,
          itemBuilder: (context, index) {
            final food = foods[index];
            return _FoodItemTile(food: food);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildLoggedMealsResults() {
    final mealsAsync = ref.watch(searchedMealEntriesProvider);

    return mealsAsync.when(
      data: (meals) {
        if (_query.isEmpty) {
          return _buildEmptyState('Search your logged meals');
        }
        // Apply meal type filter
        var filtered = meals;
        if (_selectedMealTypeFilter != null) {
          filtered = meals
              .where((m) => m.mealType == _selectedMealTypeFilter)
              .toList();
        }
        if (filtered.isEmpty) {
          return _buildEmptyState('No logged meals found');
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final entry = filtered[index];
            return _LoggedMealTile(entry: entry);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_rounded, size: 48, color: AppTheme.textMuted),
          const SizedBox(height: 12),
          Text(message,
              style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
        ],
      ),
    );
  }
}

// ── Food Item Tile ──────────────────────────────────────────────────────────

class _FoodItemTile extends StatelessWidget {
  final FoodItem food;
  const _FoodItemTile({required this.food});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.restaurant_rounded,
                color: AppTheme.primaryBlue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(food.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  'P: ${AppHelpers.formatGrams(food.defaultProtein)} · C: ${AppHelpers.formatGrams(food.defaultCarbs)} · F: ${AppHelpers.formatGrams(food.defaultFats)}',
                  style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          Text(
            '${AppHelpers.formatCalories(food.defaultCalories)} kcal',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppTheme.calorieColor,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Logged Meal Tile ────────────────────────────────────────────────────────

class _LoggedMealTile extends StatelessWidget {
  final MealEntry entry;
  const _LoggedMealTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.mealColors[entry.mealType] ?? AppTheme.primaryBlue;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(AppTheme.mealIcons[entry.mealType],
                color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.displayName,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  '${entry.mealType} · ${entry.date}',
                  style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${AppHelpers.formatCalories(entry.totalCalories)} kcal',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.calorieColor,
                  fontSize: 13,
                ),
              ),
              Text(
                'Qty: ${AppHelpers.formatCalories(entry.quantity)}',
                style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
