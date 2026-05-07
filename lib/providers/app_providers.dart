/// ============================================================================
/// MealMate - Riverpod Providers (Riverpod 3.x compatible)
/// State management for meals, goals, food items, and analytics.
/// All providers read from local storage first (offline-first).
/// ============================================================================

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../data/models/food_item.dart';
import '../../data/models/meal_entry.dart';
import '../../data/models/daily_goal.dart';
import '../../data/repositories/local_repository.dart';
import '../../data/services/sync_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ── UUID Generator ──────────────────────────────────────────────────────────
const _uuid = Uuid();

// ── Repository Provider ─────────────────────────────────────────────────────
final localRepositoryProvider = Provider<LocalRepository>((ref) {
  return LocalRepository();
});

// ── Sync Service Provider ───────────────────────────────────────────────────
final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService();
  service.initialize();
  ref.onDispose(() => service.dispose());
  return service;
});

// ── Current User ID (offline default) ───────────────────────────────────────
class CurrentUserIdNotifier extends Notifier<String> {
  @override
  String build() {
    try {
      final session = Supabase.instance.client.auth.currentSession;
      return session?.user.id ?? 'offline_user';
    } catch (_) {
      return 'offline_user';
    }
  }

  void setUserId(String id) => state = id;
}

final currentUserIdProvider =
    NotifierProvider<CurrentUserIdNotifier, String>(CurrentUserIdNotifier.new);

// ── Auth Notifier ───────────────────────────────────────────────────────────
class AuthNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<bool> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user != null) {
        ref.read(currentUserIdProvider.notifier).setUserId(response.user!.id);
        state = const AsyncValue.data(null);
        return true;
      }
      return false;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> register(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
      );
      if (response.user != null) {
        ref.read(currentUserIdProvider.notifier).setUserId(response.user!.id);
        state = const AsyncValue.data(null);
        return true;
      }
      return false;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await Supabase.instance.client.auth.signOut();
      ref.read(currentUserIdProvider.notifier).setUserId('offline_user');
    } catch (_) {}
  }
}

final authNotifierProvider =
    NotifierProvider<AuthNotifier, AsyncValue<void>>(AuthNotifier.new);

// ── Selected Date ───────────────────────────────────────────────────────────
class SelectedDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();

  void setDate(DateTime date) => state = date;
}

final selectedDateProvider =
    NotifierProvider<SelectedDateNotifier, DateTime>(SelectedDateNotifier.new);

// ══════════════════════════════════════════════════════════════════════════════
// FOOD ITEMS PROVIDERS
// ══════════════════════════════════════════════════════════════════════════════

final foodItemsProvider = FutureProvider<List<FoodItem>>((ref) async {
  final repo = ref.read(localRepositoryProvider);
  return repo.getAllFoodItems();
});

// ── Food search query ──
class FoodSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void setQuery(String q) => state = q;
}

final foodSearchQueryProvider =
    NotifierProvider<FoodSearchQueryNotifier, String>(
        FoodSearchQueryNotifier.new);

final filteredFoodItemsProvider = FutureProvider<List<FoodItem>>((ref) async {
  final query = ref.watch(foodSearchQueryProvider);
  final repo = ref.read(localRepositoryProvider);
  if (query.isEmpty) return repo.getAllFoodItems();
  return repo.searchFoodItems(query);
});

// ══════════════════════════════════════════════════════════════════════════════
// MEAL ENTRIES PROVIDERS
// ══════════════════════════════════════════════════════════════════════════════

final dailyMealEntriesProvider =
    FutureProvider<List<MealEntry>>((ref) async {
  final repo = ref.read(localRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);
  final date = ref.watch(selectedDateProvider);
  return repo.getMealEntriesForDate(userId, AppHelpers.formatDateForDb(date));
});

final groupedMealEntriesProvider =
    FutureProvider<Map<String, List<MealEntry>>>((ref) async {
  final entries = await ref.watch(dailyMealEntriesProvider.future);
  final grouped = <String, List<MealEntry>>{};
  for (final type in AppConstants.mealTypes) {
    grouped[type] = entries.where((e) => e.mealType == type).toList();
  }
  return grouped;
});

final dailyTotalsProvider =
    FutureProvider<Map<String, double>>((ref) async {
  final repo = ref.read(localRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);
  final date = ref.watch(selectedDateProvider);
  return repo.getDailyTotals(userId, AppHelpers.formatDateForDb(date));
});

// ══════════════════════════════════════════════════════════════════════════════
// DAILY GOALS PROVIDERS
// ══════════════════════════════════════════════════════════════════════════════

final dailyGoalProvider = FutureProvider<DailyGoal>((ref) async {
  final repo = ref.read(localRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);
  final date = ref.watch(selectedDateProvider);
  final dateStr = AppHelpers.formatDateForDb(date);

  final goal = await repo.getDailyGoal(userId, dateStr);
  if (goal != null) return goal;

  return DailyGoal(
    id: _uuid.v4(),
    userId: userId,
    date: dateStr,
    targetCalories: AppConstants.defaultCalories,
    targetProtein: AppConstants.defaultProtein,
    targetCarbs: AppConstants.defaultCarbs,
    targetFats: AppConstants.defaultFats,
  );
});

// ══════════════════════════════════════════════════════════════════════════════
// MEAL ENTRY NOTIFIER (Riverpod 3.x Notifier)
// ══════════════════════════════════════════════════════════════════════════════

class MealEntryNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<bool> addMealEntry({
    required String mealType,
    required String date,
    String? foodItemId,
    String? customName,
    required double quantity,
    required double totalCalories,
    required double totalProtein,
    required double totalCarbs,
    required double totalFats,
  }) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(localRepositoryProvider);
      final userId = ref.read(currentUserIdProvider);
      final entry = MealEntry(
        id: _uuid.v4(),
        userId: userId,
        date: date,
        mealType: mealType,
        foodItemId: foodItemId,
        customName: customName,
        quantity: quantity,
        totalCalories: totalCalories,
        totalProtein: totalProtein,
        totalCarbs: totalCarbs,
        totalFats: totalFats,
        syncStatus: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await repo.insertMealEntry(entry);
      ref.read(syncServiceProvider).syncPendingEntries();

      ref.invalidate(dailyMealEntriesProvider);
      ref.invalidate(groupedMealEntriesProvider);
      ref.invalidate(dailyTotalsProvider);
      ref.invalidate(weeklyAnalyticsProvider);

      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> deleteMealEntry(String id) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(localRepositoryProvider);
      await repo.deleteMealEntry(id);
      ref.invalidate(dailyMealEntriesProvider);
      ref.invalidate(groupedMealEntriesProvider);
      ref.invalidate(dailyTotalsProvider);
      ref.invalidate(weeklyAnalyticsProvider);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final mealEntryNotifierProvider =
    NotifierProvider<MealEntryNotifier, AsyncValue<void>>(
        MealEntryNotifier.new);

// ══════════════════════════════════════════════════════════════════════════════
// GOAL NOTIFIER
// ══════════════════════════════════════════════════════════════════════════════

class GoalNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<bool> saveGoal({
    required String date,
    required double targetCalories,
    required double targetProtein,
    required double targetCarbs,
    required double targetFats,
  }) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(localRepositoryProvider);
      final userId = ref.read(currentUserIdProvider);
      final goal = DailyGoal(
        id: _uuid.v4(),
        userId: userId,
        date: date,
        targetCalories: targetCalories,
        targetProtein: targetProtein,
        targetCarbs: targetCarbs,
        targetFats: targetFats,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await repo.upsertDailyGoal(goal);
      ref.invalidate(dailyGoalProvider);
      ref.invalidate(weeklyAnalyticsProvider);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

final goalNotifierProvider =
    NotifierProvider<GoalNotifier, AsyncValue<void>>(GoalNotifier.new);

// ══════════════════════════════════════════════════════════════════════════════
// ANALYTICS PROVIDERS
// ══════════════════════════════════════════════════════════════════════════════

final weeklyAnalyticsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repo = ref.read(localRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);

  final now = DateTime.now();
  final weekData = <Map<String, dynamic>>[];

  for (int i = 6; i >= 0; i--) {
    final day = now.subtract(Duration(days: i));
    final dateStr = AppHelpers.formatDateForDb(day);
    final totals = await repo.getDailyTotals(userId, dateStr);
    final goal = await repo.getDailyGoal(userId, dateStr);

    weekData.add({
      'date': day,
      'dateStr': dateStr,
      'calories': totals['calories'] ?? 0.0,
      'protein': totals['protein'] ?? 0.0,
      'carbs': totals['carbs'] ?? 0.0,
      'fats': totals['fats'] ?? 0.0,
      'targetCalories': goal?.targetCalories ?? AppConstants.defaultCalories,
      'targetProtein': goal?.targetProtein ?? AppConstants.defaultProtein,
      'targetCarbs': goal?.targetCarbs ?? AppConstants.defaultCarbs,
      'targetFats': goal?.targetFats ?? AppConstants.defaultFats,
    });
  }

  return weekData;
});

// ── Search Providers ────────────────────────────────────────────────────────

class MealSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void setQuery(String q) => state = q;
}

final mealSearchQueryProvider =
    NotifierProvider<MealSearchQueryNotifier, String>(
        MealSearchQueryNotifier.new);

class MealSearchTypeFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void setFilter(String? filter) => state = filter;
}

final mealSearchTypeFilterProvider =
    NotifierProvider<MealSearchTypeFilterNotifier, String?>(
        MealSearchTypeFilterNotifier.new);

final searchedMealEntriesProvider =
    FutureProvider<List<MealEntry>>((ref) async {
  final repo = ref.read(localRepositoryProvider);
  final userId = ref.watch(currentUserIdProvider);
  final query = ref.watch(mealSearchQueryProvider);

  if (query.isEmpty) return [];
  return repo.searchMealEntries(userId, query);
});
