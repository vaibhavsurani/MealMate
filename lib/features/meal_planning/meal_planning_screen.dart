/// ============================================================================
/// MealMate - Meal Planning Screen
/// Calendar-based meal planning for future/past dates with pre-fill
/// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/helpers.dart';
import '../../data/models/meal_entry.dart';
import '../../data/repositories/local_repository.dart';
import '../../providers/app_providers.dart';
import '../food_entry/food_entry_screen.dart';

class MealPlanningScreen extends ConsumerStatefulWidget {
  const MealPlanningScreen({super.key});

  @override
  ConsumerState<MealPlanningScreen> createState() =>
      _MealPlanningScreenState();
}

class _MealPlanningScreenState extends ConsumerState<MealPlanningScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  // Entries for the selected planning date
  List<MealEntry> _planEntries = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadEntriesForDate(_selectedDay);
  }

  Future<void> _loadEntriesForDate(DateTime date) async {
    setState(() => _isLoading = true);
    final repo = LocalRepository();
    final userId = ref.read(currentUserIdProvider);
    final dateStr = AppHelpers.formatDateForDb(date);
    final entries = await repo.getMealEntriesForDate(userId, dateStr);
    setState(() {
      _planEntries = entries;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Text(
                'Meal Planning',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                'Plan meals for upcoming days',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMuted,
                ),
              ),
            ),

            // ── Calendar ──
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceCard,
                borderRadius: BorderRadius.circular(16),
              ),
              child: TableCalendar(
                firstDay: DateTime(2024),
                lastDay: DateTime.now().add(const Duration(days: 365)),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                calendarFormat: _calendarFormat,
                onFormatChanged: (format) {
                  setState(() => _calendarFormat = format);
                },
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                  _loadEntriesForDate(selectedDay);
                },
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: AppTheme.primaryBlue,
                    shape: BoxShape.circle,
                  ),
                  defaultTextStyle:
                      const TextStyle(color: AppTheme.textPrimary),
                  weekendTextStyle:
                      const TextStyle(color: AppTheme.textSecondary),
                  outsideTextStyle:
                      TextStyle(color: AppTheme.textMuted.withOpacity(0.4)),
                  markerDecoration: const BoxDecoration(
                    color: AppTheme.accentRed,
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  leftChevronIcon: Icon(Icons.chevron_left_rounded,
                      color: AppTheme.textSecondary),
                  rightChevronIcon: Icon(Icons.chevron_right_rounded,
                      color: AppTheme.textSecondary),
                ),
                daysOfWeekStyle: const DaysOfWeekStyle(
                  weekdayStyle:
                      TextStyle(color: AppTheme.textMuted, fontSize: 12),
                  weekendStyle:
                      TextStyle(color: AppTheme.textMuted, fontSize: 12),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ── Selected Date Header ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(
                    AppHelpers.formatDateRelative(_selectedDay),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_planEntries.length} meal${_planEntries.length != 1 ? 's' : ''} planned',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Planned Meals List ──
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _planEntries.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.restaurant_menu_rounded,
                                  size: 48, color: AppTheme.textMuted),
                              const SizedBox(height: 12),
                              Text(
                                'No meals planned for this day',
                                style: TextStyle(
                                    color: AppTheme.textMuted, fontSize: 14),
                              ),
                              const SizedBox(height: 8),
                              TextButton.icon(
                                onPressed: () => _addMealForDate(),
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('Plan a meal'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _planEntries.length,
                          itemBuilder: (context, index) {
                            final entry = _planEntries[index];
                            final color = AppTheme.mealColors[entry.mealType] ??
                                AppTheme.primaryBlue;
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
                                    child: Icon(
                                      AppTheme.mealIcons[entry.mealType],
                                      color: color,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          entry.displayName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          '${entry.mealType} · ${AppHelpers.formatCalories(entry.totalCalories)} kcal',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete_outline_rounded,
                                        color: Colors.red.withOpacity(0.7),
                                        size: 20),
                                    onPressed: () async {
                                      await ref
                                          .read(mealEntryNotifierProvider.notifier)
                                          .deleteMealEntry(entry.id);
                                      _loadEntriesForDate(_selectedDay);
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),

            // ── Quick Add Buttons ──
            if (_planEntries.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _addMealForDate,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add More Meals'),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: _planEntries.isEmpty
          ? null
          : null, // FAB handled by button above
    );
  }

  void _addMealForDate() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoodEntryScreen(
          date: _selectedDay,
          mealType: 'Breakfast',
        ),
      ),
    );
    _loadEntriesForDate(_selectedDay);
  }
}
