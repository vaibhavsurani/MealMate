/// ============================================================================
/// MealMate - Local Repository
/// Offline-first data access layer. ALL reads/writes go through here first.
/// ============================================================================

import 'package:sqflite/sqflite.dart';
import '../local/database_helper.dart';
import '../models/food_item.dart';
import '../models/meal_entry.dart';
import '../models/daily_goal.dart';

class LocalRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // ── FOOD ITEMS ────────────────────────────────────────────────────────────

  Future<List<FoodItem>> getAllFoodItems() async {
    final db = await _dbHelper.database;
    final maps = await db.query('food_items', orderBy: 'name ASC');
    return maps.map((map) => FoodItem.fromJson(map)).toList();
  }

  Future<List<FoodItem>> searchFoodItems(String query) async {
    final db = await _dbHelper.database;
    final maps = await db.query('food_items',
        where: 'name LIKE ?', whereArgs: ['%$query%'], orderBy: 'name ASC');
    return maps.map((map) => FoodItem.fromJson(map)).toList();
  }

  Future<void> upsertFoodItem(FoodItem item) async {
    final db = await _dbHelper.database;
    await db.insert('food_items', item.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> batchInsertFoodItems(List<FoodItem> items) async {
    final db = await _dbHelper.database;
    final batch = db.batch();
    for (final item in items) {
      batch.insert('food_items', item.toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  // ── MEAL ENTRIES ──────────────────────────────────────────────────────────

  Future<List<MealEntry>> getMealEntriesForDate(String userId, String date) async {
    final db = await _dbHelper.database;
    final maps = await db.query('meal_entries',
        where: 'user_id = ? AND date = ?', whereArgs: [userId, date],
        orderBy: 'created_at ASC');
    return maps.map((map) => MealEntry.fromJson(map)).toList();
  }

  Future<List<MealEntry>> getMealEntriesForDateRange(
      String userId, String startDate, String endDate) async {
    final db = await _dbHelper.database;
    final maps = await db.query('meal_entries',
        where: 'user_id = ? AND date >= ? AND date <= ?',
        whereArgs: [userId, startDate, endDate],
        orderBy: 'date ASC, created_at ASC');
    return maps.map((map) => MealEntry.fromJson(map)).toList();
  }

  Future<void> insertMealEntry(MealEntry entry) async {
    final db = await _dbHelper.database;
    await db.insert('meal_entries', entry.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateMealEntry(MealEntry entry) async {
    final db = await _dbHelper.database;
    await db.update('meal_entries', entry.toJson(),
        where: 'id = ?', whereArgs: [entry.id]);
  }

  Future<void> deleteMealEntry(String id) async {
    final db = await _dbHelper.database;
    await db.delete('meal_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<MealEntry>> getPendingSyncEntries() async {
    final db = await _dbHelper.database;
    final maps = await db.query('meal_entries',
        where: 'sync_status = ?', whereArgs: [0]);
    return maps.map((map) => MealEntry.fromJson(map)).toList();
  }

  Future<void> markAsSynced(String id) async {
    final db = await _dbHelper.database;
    await db.update('meal_entries', {'sync_status': 1},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<List<MealEntry>> searchMealEntries(String userId, String query) async {
    final db = await _dbHelper.database;
    final maps = await db.query('meal_entries',
        where: 'user_id = ? AND custom_name LIKE ?',
        whereArgs: [userId, '%$query%'],
        orderBy: 'date DESC, created_at DESC');
    return maps.map((map) => MealEntry.fromJson(map)).toList();
  }

  // ── DAILY GOALS ───────────────────────────────────────────────────────────

  Future<DailyGoal?> getDailyGoal(String userId, String date) async {
    final db = await _dbHelper.database;
    final maps = await db.query('daily_goals',
        where: 'user_id = ? AND date = ?', whereArgs: [userId, date], limit: 1);
    if (maps.isEmpty) return null;
    return DailyGoal.fromJson(maps.first);
  }

  Future<void> upsertDailyGoal(DailyGoal goal) async {
    final db = await _dbHelper.database;
    await db.insert('daily_goals', goal.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<DailyGoal>> getDailyGoalsForRange(
      String userId, String startDate, String endDate) async {
    final db = await _dbHelper.database;
    final maps = await db.query('daily_goals',
        where: 'user_id = ? AND date >= ? AND date <= ?',
        whereArgs: [userId, startDate, endDate], orderBy: 'date ASC');
    return maps.map((map) => DailyGoal.fromJson(map)).toList();
  }

  // ── ANALYTICS ─────────────────────────────────────────────────────────────

  Future<Map<String, double>> getDailyTotals(String userId, String date) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('''
      SELECT COALESCE(SUM(total_calories), 0) as calories,
             COALESCE(SUM(total_protein), 0) as protein,
             COALESCE(SUM(total_carbs), 0) as carbs,
             COALESCE(SUM(total_fats), 0) as fats
      FROM meal_entries WHERE user_id = ? AND date = ?
    ''', [userId, date]);
    if (result.isEmpty) {
      return {'calories': 0, 'protein': 0, 'carbs': 0, 'fats': 0};
    }
    return {
      'calories': (result.first['calories'] as num).toDouble(),
      'protein': (result.first['protein'] as num).toDouble(),
      'carbs': (result.first['carbs'] as num).toDouble(),
      'fats': (result.first['fats'] as num).toDouble(),
    };
  }
}
