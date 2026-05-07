/// ============================================================================
/// MealMate - Analytics Dashboard Screen
/// Weekly calorie trends, goal achievement, and macro breakdown
/// Uses custom-painted bar chart (no external chart library needed)
/// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/helpers.dart';
import '../../providers/app_providers.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(weeklyAnalyticsProvider);

    return Scaffold(
      body: SafeArea(
        child: analyticsAsync.when(
          data: (weekData) => _buildContent(context, weekData),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }

  Widget _buildContent(
      BuildContext context, List<Map<String, dynamic>> weekData) {
    double totalCal = 0, totalTarget = 0;
    double totalPro = 0, totalCarbs = 0, totalFats = 0;
    int daysWithData = 0;

    for (final day in weekData) {
      final cal = (day['calories'] as double);
      totalCal += cal;
      totalTarget += (day['targetCalories'] as double);
      totalPro += (day['protein'] as double);
      totalCarbs += (day['carbs'] as double);
      totalFats += (day['fats'] as double);
      if (cal > 0) daysWithData++;
    }

    final avgCal = daysWithData > 0 ? totalCal / daysWithData : 0.0;
    final avgTarget = totalTarget / 7;
    final achievementPct = totalTarget > 0
        ? ((totalCal / totalTarget) * 100).clamp(0.0, 200.0)
        : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          const Text('Analytics',
              style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -1)),
          Text('Your 7-day nutrition overview',
              style: TextStyle(fontSize: 14, color: AppTheme.textMuted)),
          const SizedBox(height: 20),

          // ── Summary Cards ──
          Row(children: [
            Expanded(
                child: _SummaryCard(
                    title: 'Avg Daily',
                    value: AppHelpers.formatCalories(avgCal),
                    unit: 'kcal',
                    color: AppTheme.calorieColor,
                    icon: Icons.local_fire_department_rounded)),
            const SizedBox(width: 10),
            Expanded(
                child: _SummaryCard(
                    title: 'Goal Achievement',
                    value: '${achievementPct.toStringAsFixed(0)}%',
                    unit: 'of target',
                    color: achievementPct >= 80
                        ? AppTheme.primaryBlue
                        : AppTheme.accentRed,
                    icon: Icons.emoji_events_rounded)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
                child: _SummaryCard(
                    title: 'Days Tracked',
                    value: '$daysWithData',
                    unit: 'of 7 days',
                    color: AppTheme.proteinColor,
                    icon: Icons.calendar_today_rounded)),
            const SizedBox(width: 10),
            Expanded(
                child: _SummaryCard(
                    title: 'Target Avg',
                    value: AppHelpers.formatCalories(avgTarget),
                    unit: 'kcal/day',
                    color: AppTheme.fatsColor,
                    icon: Icons.flag_rounded)),
          ]),
          const SizedBox(height: 24),

          // ── Weekly Calorie Bar Chart (Custom) ──
          const _SectionHeader(title: 'Weekly Calorie Trend'),
          const SizedBox(height: 12),
          _CustomBarChart(weekData: weekData),
          const SizedBox(height: 24),

          // ── Macro Breakdown ──
          const _SectionHeader(title: 'Weekly Macro Averages'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceCard,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(children: [
              _MacroRow(
                  label: 'Protein',
                  value: daysWithData > 0 ? totalPro / daysWithData : 0,
                  color: AppTheme.proteinColor,
                  icon: Icons.fitness_center_rounded),
              const SizedBox(height: 12),
              _MacroRow(
                  label: 'Carbohydrates',
                  value: daysWithData > 0 ? totalCarbs / daysWithData : 0,
                  color: AppTheme.carbsColor,
                  icon: Icons.grain_rounded),
              const SizedBox(height: 12),
              _MacroRow(
                  label: 'Fats',
                  value: daysWithData > 0 ? totalFats / daysWithData : 0,
                  color: AppTheme.fatsColor,
                  icon: Icons.water_drop_rounded),
            ]),
          ),
          const SizedBox(height: 24),

          // ── Daily Goal Achievement ──
          const _SectionHeader(title: 'Daily Goal Achievement'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceCard,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: weekData.map((day) {
                final date = day['date'] as DateTime;
                final cal = day['calories'] as double;
                final target = day['targetCalories'] as double;
                final pct = AppHelpers.calculateProgress(cal, target);
                final pctDisplay = AppHelpers.calculatePercentage(cal, target);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(children: [
                    SizedBox(
                      width: 40,
                      child: Text(DateFormat('EEE').format(date),
                          style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textMuted,
                              fontWeight: FontWeight.w500)),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 8,
                          backgroundColor: Colors.black.withValues(alpha: 0.06),
                          valueColor: AlwaysStoppedAnimation(pct >= 1.0
                              ? AppTheme.accentRed
                              : pct >= 0.8
                                  ? AppTheme.primaryBlue
                                  : AppTheme.proteinColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 42,
                      child: Text('${pctDisplay.toStringAsFixed(0)}%',
                          textAlign: TextAlign.end,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: pct >= 1.0
                                  ? AppTheme.accentRed
                                  : AppTheme.textSecondary)),
                    ),
                  ]),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// CUSTOM BAR CHART (No external library dependency)
// ══════════════════════════════════════════════════════════════════════════════

class _CustomBarChart extends StatelessWidget {
  final List<Map<String, dynamic>> weekData;
  const _CustomBarChart({required this.weekData});

  @override
  Widget build(BuildContext context) {
    double maxVal = 500;
    for (final day in weekData) {
      final cal = day['calories'] as double;
      final target = day['targetCalories'] as double;
      if (cal > maxVal) maxVal = cal;
      if (target > maxVal) maxVal = target;
    }
    maxVal *= 1.15;

    return Container(
      height: 220,
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: weekData.asMap().entries.map((entry) {
          final data = entry.value;
          final cal = data['calories'] as double;
          final target = data['targetCalories'] as double;
          final date = data['date'] as DateTime;
          final isOverTarget = cal > target;
          final heightFraction = maxVal > 0 ? (cal / maxVal) : 0.0;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // ── Calorie label ──
                  if (cal > 0)
                    Text(
                      AppHelpers.formatCalories(cal),
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: isOverTarget
                            ? AppTheme.accentRed
                            : AppTheme.primaryLight,
                      ),
                    ),
                  const SizedBox(height: 4),
                  // ── Bar ──
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    height: (170 * heightFraction).clamp(0.0, 170.0),
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(6),
                        topRight: Radius.circular(6),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: isOverTarget
                            ? [
                                AppTheme.accentRed.withOpacity(0.4),
                                AppTheme.accentRed
                              ]
                            : [
                                AppTheme.primaryBlue.withOpacity(0.4),
                                AppTheme.primaryBlue
                              ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // ── Day label ──
                  Text(
                    DateFormat('EEE').format(date),
                    style: TextStyle(
                      fontSize: 10,
                      color: AppTheme.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Summary Card ────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final String title, value, unit;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Expanded(
                child: Text(title,
                    style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w800, color: color)),
          Text(unit,
              style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        ],
      ),
    );
  }
}

// ── Section Header ──────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700));
  }
}

// ── Macro Row ───────────────────────────────────────────────────────────────

class _MacroRow extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final IconData icon;

  const _MacroRow({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
      const SizedBox(width: 12),
      Expanded(
          child: Text(label,
              style: const TextStyle(fontWeight: FontWeight.w500))),
      Text('${AppHelpers.formatCalories(value)}g / day',
          style: TextStyle(
              fontWeight: FontWeight.w700, color: color, fontSize: 14)),
    ]);
  }
}
