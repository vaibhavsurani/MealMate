/// ============================================================================
/// MealMate - Daily Tracking Screen (Home)
/// Shows calorie progress, macro breakdown, and meal sections for the day.
/// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/helpers.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/meal_entry.dart';
import '../../providers/app_providers.dart';
import '../food_entry/food_entry_screen.dart';

class DailyTrackingScreen extends ConsumerWidget {
  const DailyTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final totalsAsync = ref.watch(dailyTotalsProvider);
    final goalAsync = ref.watch(dailyGoalProvider);
    final groupedAsync = ref.watch(groupedMealEntriesProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppHelpers.getGreeting(),
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'MealMate',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Date selector row
                    _DateSelector(
                      selectedDate: selectedDate,
                      onDateChanged: (date) {
                        ref.read(selectedDateProvider.notifier).setDate(date);
                      },
                    ),
                  ],
                ),
              ),
            ),

            // ── Calorie Progress Card ──
            SliverToBoxAdapter(
              child: totalsAsync.when(
                data: (totals) => goalAsync.when(
                  data: (goal) => _CalorieProgressCard(
                    consumed: totals['calories'] ?? 0,
                    target: goal.targetCalories,
                    protein: totals['protein'] ?? 0,
                    targetProtein: goal.targetProtein,
                    carbs: totals['carbs'] ?? 0,
                    targetCarbs: goal.targetCarbs,
                    fats: totals['fats'] ?? 0,
                    targetFats: goal.targetFats,
                  ),
                  loading: () => const _LoadingCard(),
                  error: (e, _) => _ErrorCard(message: e.toString()),
                ),
                loading: () => const _LoadingCard(),
                error: (e, _) => _ErrorCard(message: e.toString()),
              ),
            ),

            // ── Meal Sections ──
            SliverToBoxAdapter(
              child: groupedAsync.when(
                data: (grouped) => Column(
                  children: AppConstants.mealTypes.map((type) {
                    return _MealSection(
                      mealType: type,
                      entries: grouped[type] ?? [],
                      date: selectedDate,
                      ref: ref,
                    );
                  }).toList(),
                ),
                loading: () => const _LoadingCard(),
                error: (e, _) => _ErrorCard(message: e.toString()),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),

      // ── FAB to quick-add meal ──
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FoodEntryScreen(
                date: selectedDate,
                mealType: _getDefaultMealType(),
              ),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Meal'),
      ),
    );
  }

  String _getDefaultMealType() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Breakfast';
    if (hour < 15) return 'Lunch';
    if (hour < 20) return 'Dinner';
    return 'Snack';
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// DATE SELECTOR WIDGET
// ══════════════════════════════════════════════════════════════════════════════

class _DateSelector extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;

  const _DateSelector({required this.selectedDate, required this.onDateChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () {
            onDateChanged(selectedDate.subtract(const Duration(days: 1)));
          },
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.surfaceCard,
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime(2024),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (picked != null) onDateChanged(picked);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.surfaceCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  AppHelpers.formatDateRelative(selectedDate),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: () {
            onDateChanged(selectedDate.add(const Duration(days: 1)));
          },
          icon: const Icon(Icons.chevron_right_rounded, size: 28),
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.surfaceCard,
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// CALORIE PROGRESS CARD
// ══════════════════════════════════════════════════════════════════════════════

class _CalorieProgressCard extends StatelessWidget {
  final double consumed, target;
  final double protein, targetProtein;
  final double carbs, targetCarbs;
  final double fats, targetFats;

  const _CalorieProgressCard({
    required this.consumed, required this.target,
    required this.protein, required this.targetProtein,
    required this.carbs, required this.targetCarbs,
    required this.fats, required this.targetFats,
  });

  @override
  Widget build(BuildContext context) {
    final progress = AppHelpers.calculateProgress(consumed, target);
    final remaining = (target - consumed).clamp(0.0, target);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.surfaceCard,
            AppTheme.surfaceElevated.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          // ── Circular progress ──
          Row(
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 8,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.black.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation(
                          progress >= 1.0
                              ? AppTheme.accentRed
                              : AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppHelpers.formatCalories(consumed),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'kcal',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Calories',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${AppHelpers.formatCalories(remaining)} kcal remaining',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: progress >= 1.0
                            ? AppTheme.accentRed
                            : AppTheme.primaryLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Target: ${AppHelpers.formatCalories(target)} kcal',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${AppHelpers.calculatePercentage(consumed, target).toStringAsFixed(0)}% of daily goal',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // ── Macro bars ──
          Row(
            children: [
              Expanded(
                child: _MacroBar(
                  label: 'Protein',
                  current: protein,
                  target: targetProtein,
                  color: AppTheme.proteinColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MacroBar(
                  label: 'Carbs',
                  current: carbs,
                  target: targetCarbs,
                  color: AppTheme.carbsColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MacroBar(
                  label: 'Fats',
                  current: fats,
                  target: targetFats,
                  color: AppTheme.fatsColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  final String label;
  final double current, target;
  final Color color;

  const _MacroBar({
    required this.label,
    required this.current,
    required this.target,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = AppHelpers.calculateProgress(current, target);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: Colors.black.withValues(alpha: 0.08),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${AppHelpers.formatGrams(current)} / ${AppHelpers.formatGrams(target)}',
          style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// MEAL SECTION
// ══════════════════════════════════════════════════════════════════════════════

class _MealSection extends StatelessWidget {
  final String mealType;
  final List<MealEntry> entries;
  final DateTime date;
  final WidgetRef ref;

  const _MealSection({
    required this.mealType,
    required this.entries,
    required this.date,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.mealColors[mealType] ?? AppTheme.primaryBlue;
    final icon = AppTheme.mealIcons[mealType] ?? Icons.restaurant_rounded;
    final totalCal = entries.fold<double>(0, (sum, e) => sum + e.totalCalories);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Column(
        children: [
          // ── Section Header ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mealType,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        entries.isEmpty
                            ? 'No items logged'
                            : '${entries.length} item${entries.length > 1 ? 's' : ''} · ${AppHelpers.formatCalories(totalCal)} kcal',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FoodEntryScreen(
                          date: date,
                          mealType: mealType,
                        ),
                      ),
                    );
                  },
                  icon: Icon(Icons.add_circle_rounded, color: color),
                  tooltip: 'Add to $mealType',
                ),
              ],
            ),
          ),

          // ── Entry items ──
          if (entries.isNotEmpty)
            ...entries.map((entry) => _MealEntryTile(
                  entry: entry,
                  color: color,
                  ref: ref,
                )),

          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                'Tap + to add food',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textMuted,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// MEAL ENTRY TILE
// ══════════════════════════════════════════════════════════════════════════════

class _MealEntryTile extends StatelessWidget {
  final MealEntry entry;
  final Color color;
  final WidgetRef ref;

  const _MealEntryTile({
    required this.entry,
    required this.color,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.red),
      ),
      onDismissed: (_) {
        ref.read(mealEntryNotifierProvider.notifier).deleteMealEntry(entry.id);
        AppHelpers.showSuccessSnackBar(context, 'Entry deleted');
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 36,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.displayName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Qty: ${AppHelpers.formatCalories(entry.quantity)} · P: ${AppHelpers.formatGrams(entry.totalProtein)} · C: ${AppHelpers.formatGrams(entry.totalCarbs)} · F: ${AppHelpers.formatGrams(entry.totalFats)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${AppHelpers.formatCalories(entry.totalCalories)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.calorieColor,
                  ),
                ),
                Text(
                  'kcal',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
            if (!entry.syncStatus)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Icon(
                  Icons.cloud_off_rounded,
                  size: 14,
                  color: AppTheme.accentRed.withOpacity(0.7),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Helper Widgets ──────────────────────────────────────────────────────────

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text('Error: $message',
          style: const TextStyle(color: Color(0xFFCF6679))),
    );
  }
}
