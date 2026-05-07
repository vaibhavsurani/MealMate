/// ============================================================================
/// MealMate - Local Database Helper (SQLite)
/// Manages the local SQLite database for offline-first architecture.
/// All reads/writes hit this database first before syncing to Supabase.
/// ============================================================================

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  /// Returns the singleton database instance, creating it if necessary
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initializes the database and creates tables
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'mealmate.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  /// Creates all required tables on first database initialization
  Future<void> _onCreate(Database db, int version) async {
    // ── Food Items Table ──
    await db.execute('''
      CREATE TABLE food_items (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        default_calories REAL NOT NULL DEFAULT 0,
        default_protein REAL NOT NULL DEFAULT 0,
        default_carbs REAL NOT NULL DEFAULT 0,
        default_fats REAL NOT NULL DEFAULT 0,
        category TEXT,
        created_at TEXT
      )
    ''');

    // ── Daily Goals Table ──
    await db.execute('''
      CREATE TABLE daily_goals (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        date TEXT NOT NULL,
        target_calories REAL NOT NULL DEFAULT 2000,
        target_protein REAL NOT NULL DEFAULT 50,
        target_carbs REAL NOT NULL DEFAULT 250,
        target_fats REAL NOT NULL DEFAULT 65,
        created_at TEXT,
        updated_at TEXT,
        UNIQUE(user_id, date)
      )
    ''');

    // ── Meal Entries Table ──
    await db.execute('''
      CREATE TABLE meal_entries (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        date TEXT NOT NULL,
        meal_type TEXT NOT NULL,
        food_item_id TEXT,
        custom_name TEXT,
        quantity REAL NOT NULL DEFAULT 1,
        total_calories REAL NOT NULL DEFAULT 0,
        total_protein REAL NOT NULL DEFAULT 0,
        total_carbs REAL NOT NULL DEFAULT 0,
        total_fats REAL NOT NULL DEFAULT 0,
        sync_status INTEGER NOT NULL DEFAULT 0,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // ── Indexes for performance ──
    await db.execute(
        'CREATE INDEX idx_meal_entries_date ON meal_entries(user_id, date)');
    await db.execute(
        'CREATE INDEX idx_meal_entries_sync ON meal_entries(sync_status)');
    await db.execute(
        'CREATE INDEX idx_daily_goals_date ON daily_goals(user_id, date)');
    await db.execute(
        'CREATE INDEX idx_food_items_name ON food_items(name)');

    // ── Seed default food items ──
    await _seedFoodItems(db);
  }

  /// Seeds the database with common food items for offline use
  Future<void> _seedFoodItems(Database db) async {
    final foodItems = [
      {'id': 'f1', 'name': 'Chicken Breast (100g)', 'default_calories': 165.0, 'default_protein': 31.0, 'default_carbs': 0.0, 'default_fats': 3.6, 'category': 'Protein'},
      {'id': 'f2', 'name': 'Brown Rice (1 cup)', 'default_calories': 216.0, 'default_protein': 5.0, 'default_carbs': 45.0, 'default_fats': 1.8, 'category': 'Grains'},
      {'id': 'f3', 'name': 'Salmon Fillet (100g)', 'default_calories': 208.0, 'default_protein': 20.0, 'default_carbs': 0.0, 'default_fats': 13.0, 'category': 'Protein'},
      {'id': 'f4', 'name': 'Banana', 'default_calories': 105.0, 'default_protein': 1.3, 'default_carbs': 27.0, 'default_fats': 0.4, 'category': 'Fruits'},
      {'id': 'f5', 'name': 'Apple', 'default_calories': 95.0, 'default_protein': 0.5, 'default_carbs': 25.0, 'default_fats': 0.3, 'category': 'Fruits'},
      {'id': 'f6', 'name': 'Egg (1 large)', 'default_calories': 78.0, 'default_protein': 6.0, 'default_carbs': 0.6, 'default_fats': 5.0, 'category': 'Protein'},
      {'id': 'f7', 'name': 'Greek Yogurt (1 cup)', 'default_calories': 130.0, 'default_protein': 12.0, 'default_carbs': 9.0, 'default_fats': 4.5, 'category': 'Dairy'},
      {'id': 'f8', 'name': 'Whole Wheat Bread (1 slice)', 'default_calories': 81.0, 'default_protein': 4.0, 'default_carbs': 14.0, 'default_fats': 1.1, 'category': 'Grains'},
      {'id': 'f9', 'name': 'Avocado (1 medium)', 'default_calories': 240.0, 'default_protein': 3.0, 'default_carbs': 12.0, 'default_fats': 22.0, 'category': 'Fruits'},
      {'id': 'f10', 'name': 'Broccoli (1 cup)', 'default_calories': 55.0, 'default_protein': 3.7, 'default_carbs': 11.0, 'default_fats': 0.6, 'category': 'Vegetables'},
      {'id': 'f11', 'name': 'Oatmeal (1 cup)', 'default_calories': 154.0, 'default_protein': 5.0, 'default_carbs': 27.0, 'default_fats': 2.6, 'category': 'Grains'},
      {'id': 'f12', 'name': 'Almonds (1 oz)', 'default_calories': 164.0, 'default_protein': 6.0, 'default_carbs': 6.0, 'default_fats': 14.0, 'category': 'Nuts'},
      {'id': 'f13', 'name': 'Sweet Potato (1 medium)', 'default_calories': 103.0, 'default_protein': 2.3, 'default_carbs': 24.0, 'default_fats': 0.1, 'category': 'Vegetables'},
      {'id': 'f14', 'name': 'Cottage Cheese (1 cup)', 'default_calories': 206.0, 'default_protein': 28.0, 'default_carbs': 6.0, 'default_fats': 9.0, 'category': 'Dairy'},
      {'id': 'f15', 'name': 'Spinach (1 cup raw)', 'default_calories': 7.0, 'default_protein': 0.9, 'default_carbs': 1.1, 'default_fats': 0.1, 'category': 'Vegetables'},
      {'id': 'f16', 'name': 'Milk (1 cup)', 'default_calories': 149.0, 'default_protein': 8.0, 'default_carbs': 12.0, 'default_fats': 8.0, 'category': 'Dairy'},
      {'id': 'f17', 'name': 'Turkey Breast (100g)', 'default_calories': 135.0, 'default_protein': 30.0, 'default_carbs': 0.0, 'default_fats': 1.0, 'category': 'Protein'},
      {'id': 'f18', 'name': 'Pasta (1 cup cooked)', 'default_calories': 220.0, 'default_protein': 8.0, 'default_carbs': 43.0, 'default_fats': 1.3, 'category': 'Grains'},
      {'id': 'f19', 'name': 'Orange', 'default_calories': 62.0, 'default_protein': 1.2, 'default_carbs': 15.0, 'default_fats': 0.2, 'category': 'Fruits'},
      {'id': 'f20', 'name': 'Peanut Butter (2 tbsp)', 'default_calories': 188.0, 'default_protein': 8.0, 'default_carbs': 6.0, 'default_fats': 16.0, 'category': 'Nuts'},
      {'id': 'f21', 'name': 'Lentils (1 cup cooked)', 'default_calories': 230.0, 'default_protein': 18.0, 'default_carbs': 40.0, 'default_fats': 0.8, 'category': 'Legumes'},
      {'id': 'f22', 'name': 'Grilled Paneer (100g)', 'default_calories': 265.0, 'default_protein': 18.0, 'default_carbs': 1.2, 'default_fats': 20.0, 'category': 'Dairy'},
      {'id': 'f23', 'name': 'White Rice (1 cup)', 'default_calories': 206.0, 'default_protein': 4.3, 'default_carbs': 45.0, 'default_fats': 0.4, 'category': 'Grains'},
      {'id': 'f24', 'name': 'Chapati (1 medium)', 'default_calories': 120.0, 'default_protein': 3.5, 'default_carbs': 20.0, 'default_fats': 3.0, 'category': 'Grains'},
      {'id': 'f25', 'name': 'Dal Fry (1 cup)', 'default_calories': 150.0, 'default_protein': 9.0, 'default_carbs': 20.0, 'default_fats': 4.0, 'category': 'Legumes'},
      {'id': 'f26', 'name': 'Mixed Veg Curry (1 cup)', 'default_calories': 130.0, 'default_protein': 4.0, 'default_carbs': 18.0, 'default_fats': 5.0, 'category': 'Vegetables'},
      {'id': 'f27', 'name': 'Protein Shake (1 scoop)', 'default_calories': 120.0, 'default_protein': 24.0, 'default_carbs': 3.0, 'default_fats': 1.0, 'category': 'Supplements'},
      {'id': 'f28', 'name': 'Coffee with Milk', 'default_calories': 50.0, 'default_protein': 2.0, 'default_carbs': 5.0, 'default_fats': 2.0, 'category': 'Beverages'},
      {'id': 'f29', 'name': 'Green Tea', 'default_calories': 2.0, 'default_protein': 0.0, 'default_carbs': 0.0, 'default_fats': 0.0, 'category': 'Beverages'},
      {'id': 'f30', 'name': 'Smoothie Bowl', 'default_calories': 280.0, 'default_protein': 8.0, 'default_carbs': 45.0, 'default_fats': 8.0, 'category': 'Beverages'},
    ];

    final batch = db.batch();
    for (final item in foodItems) {
      batch.insert('food_items', {
        ...item,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
    await batch.commit(noResult: true);
  }

  /// Closes the database connection
  Future<void> close() async {
    final db = await database;
    db.close();
    _database = null;
  }
}
