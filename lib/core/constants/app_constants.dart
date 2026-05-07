/// ============================================================================
/// MealMate - Application Constants
/// Centralized configuration values used across the app
/// ============================================================================

class AppConstants {
  AppConstants._();

  // ── App Info ──────────────────────────────────────────────────────────────
  static const String appName = 'MealMate';
  static const String appTagline = 'Smart Meal Planner & Nutrition Tracker';

  // ── Supabase Configuration ────────────────────────────────────────────────
  // Replace these with your actual Supabase project credentials
  static const String supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
  static const String supabaseAnonKey = 'YOUR_ANON_KEY';

  // ── Database Table Names ──────────────────────────────────────────────────
  static const String usersTable = 'users';
  static const String dailyGoalsTable = 'daily_goals';
  static const String foodItemsTable = 'food_items';
  static const String mealEntriesTable = 'meal_entries';

  // ── Default Nutrition Goals ───────────────────────────────────────────────
  static const double defaultCalories = 2000;
  static const double defaultProtein = 50;
  static const double defaultCarbs = 250;
  static const double defaultFats = 65;

  // ── Meal Types ────────────────────────────────────────────────────────────
  static const List<String> mealTypes = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
  ];

  // ── Sync Settings ─────────────────────────────────────────────────────────
  static const Duration syncInterval = Duration(minutes: 5);
  static const int maxSyncRetries = 3;
}
