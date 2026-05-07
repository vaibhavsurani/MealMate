/// ============================================================================
/// MealMate - Goals Screen
/// Set and manage daily calorie and macro targets
/// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/helpers.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/app_providers.dart';
import '../auth/auth_screen.dart';

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatsController = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    super.dispose();
  }

  void _initializeControllers(dynamic goal) {
    if (!_initialized) {
      _caloriesController.text = goal.targetCalories.toStringAsFixed(0);
      _proteinController.text = goal.targetProtein.toStringAsFixed(0);
      _carbsController.text = goal.targetCarbs.toStringAsFixed(0);
      _fatsController.text = goal.targetFats.toStringAsFixed(0);
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final goalAsync = ref.watch(dailyGoalProvider);
    final selectedDate = ref.watch(selectedDateProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Daily Goals',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout_rounded, color: AppTheme.accentRed),
                    onPressed: () async {
                      await ref.read(authNotifierProvider.notifier).logout();
                      if (context.mounted) {
                        Navigator.of(context, rootNavigator: true).pushReplacement(
                          MaterialPageRoute(builder: (_) => const AuthScreen()),
                        );
                      }
                    },
                  ),
                ],
              ),
              Text(
                'Set your nutrition targets',
                style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 8),

              // ── Date display ──
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceCard,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        color: AppTheme.primaryBlue, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      'Setting goals for: ${AppHelpers.formatDateRelative(selectedDate)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              goalAsync.when(
                data: (goal) {
                  _initializeControllers(goal);
                  return _buildGoalForm(selectedDate);
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoalForm(DateTime selectedDate) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Calorie Target ──
          _GoalInputCard(
            title: 'Daily Calorie Target',
            icon: Icons.local_fire_department_rounded,
            color: AppTheme.calorieColor,
            controller: _caloriesController,
            unit: 'kcal',
            hint: '2000',
          ),
          const SizedBox(height: 14),

          // ── Protein Target ──
          _GoalInputCard(
            title: 'Protein Target',
            icon: Icons.fitness_center_rounded,
            color: AppTheme.proteinColor,
            controller: _proteinController,
            unit: 'grams',
            hint: '50',
          ),
          const SizedBox(height: 14),

          // ── Carbs Target ──
          _GoalInputCard(
            title: 'Carbohydrate Target',
            icon: Icons.grain_rounded,
            color: AppTheme.carbsColor,
            controller: _carbsController,
            unit: 'grams',
            hint: '250',
          ),
          const SizedBox(height: 14),

          // ── Fats Target ──
          _GoalInputCard(
            title: 'Fat Target',
            icon: Icons.water_drop_rounded,
            color: AppTheme.fatsColor,
            controller: _fatsController,
            unit: 'grams',
            hint: '65',
          ),
          const SizedBox(height: 24),

          // ── Preset Buttons ──
          const Text('Quick Presets',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PresetChip(
                label: 'Weight Loss',
                onTap: () => _applyPreset(1500, 60, 150, 50),
              ),
              _PresetChip(
                label: 'Maintenance',
                onTap: () => _applyPreset(2000, 50, 250, 65),
              ),
              _PresetChip(
                label: 'Muscle Gain',
                onTap: () => _applyPreset(2800, 120, 350, 80),
              ),
              _PresetChip(
                label: 'High Protein',
                onTap: () => _applyPreset(2200, 150, 200, 70),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // ── Save Button ──
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => _saveGoal(selectedDate),
              icon: const Icon(Icons.save_rounded),
              label: const Text('Save Goals'),
            ),
          ),

          const SizedBox(height: 16),

          // ── Reset to defaults ──
          Center(
            child: TextButton(
              onPressed: () => _applyPreset(
                AppConstants.defaultCalories,
                AppConstants.defaultProtein,
                AppConstants.defaultCarbs,
                AppConstants.defaultFats,
              ),
              child: Text(
                'Reset to Defaults',
                style: TextStyle(color: AppTheme.textMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _applyPreset(double cal, double pro, double carbs, double fats) {
    setState(() {
      _caloriesController.text = cal.toStringAsFixed(0);
      _proteinController.text = pro.toStringAsFixed(0);
      _carbsController.text = carbs.toStringAsFixed(0);
      _fatsController.text = fats.toStringAsFixed(0);
    });
  }

  void _saveGoal(DateTime selectedDate) {
    if (!_formKey.currentState!.validate()) return;

    final cal = double.tryParse(_caloriesController.text);
    final pro = double.tryParse(_proteinController.text);
    final carbs = double.tryParse(_carbsController.text);
    final fats = double.tryParse(_fatsController.text);

    if (cal == null || pro == null || carbs == null || fats == null) {
      AppHelpers.showErrorSnackBar(context, 'Please enter valid numbers');
      return;
    }

    if (cal <= 0 || pro <= 0 || carbs <= 0 || fats <= 0) {
      AppHelpers.showErrorSnackBar(
          context, 'All targets must be greater than 0');
      return;
    }

    final dateStr = AppHelpers.formatDateForDb(selectedDate);
    ref.read(goalNotifierProvider.notifier).saveGoal(
      date: dateStr,
      targetCalories: cal,
      targetProtein: pro,
      targetCarbs: carbs,
      targetFats: fats,
    );

    AppHelpers.showSuccessSnackBar(context, 'Goals saved successfully!');
  }
}

// ── Goal Input Card ─────────────────────────────────────────────────────────

class _GoalInputCard extends StatelessWidget {
  final String title, unit, hint;
  final IconData icon;
  final Color color;
  final TextEditingController controller;

  const _GoalInputCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.controller,
    required this.unit,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary)),
                const SizedBox(height: 4),
                TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    suffixText: unit,
                    suffixStyle: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 13,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                    filled: false,
                  ),
                  validator: (v) =>
                      AppHelpers.validatePositiveNumber(v, title),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Preset Chip ─────────────────────────────────────────────────────────────

class _PresetChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PresetChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: AppTheme.surfaceElevated,
      side: BorderSide(color: AppTheme.primaryBlue.withOpacity(0.2)),
      labelStyle: const TextStyle(
        color: AppTheme.textSecondary,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
