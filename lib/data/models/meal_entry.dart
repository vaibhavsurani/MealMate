/// ============================================================================
/// MealMate - Meal Entry Model
/// Represents a single food entry logged for a specific meal on a date
/// ============================================================================

class MealEntry {
  final String id;
  final String userId;
  final String date; // 'yyyy-MM-dd' format
  final String mealType; // Breakfast, Lunch, Dinner, Snack
  final String? foodItemId;
  final String? customName;
  final double quantity;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFats;
  final bool syncStatus; // true = synced, false = pending sync
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const MealEntry({
    required this.id,
    required this.userId,
    required this.date,
    required this.mealType,
    this.foodItemId,
    this.customName,
    required this.quantity,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFats,
    this.syncStatus = false,
    this.createdAt,
    this.updatedAt,
  });

  /// The display name for this entry (food item name or custom name)
  String get displayName => customName ?? 'Food Item';

  /// Creates a MealEntry from a JSON map
  factory MealEntry.fromJson(Map<String, dynamic> json) {
    return MealEntry(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      date: json['date'] as String,
      mealType: json['meal_type'] as String,
      foodItemId: json['food_item_id'] as String?,
      customName: json['custom_name'] as String?,
      quantity: (json['quantity'] as num).toDouble(),
      totalCalories: (json['total_calories'] as num).toDouble(),
      totalProtein: (json['total_protein'] as num).toDouble(),
      totalCarbs: (json['total_carbs'] as num).toDouble(),
      totalFats: (json['total_fats'] as num).toDouble(),
      syncStatus: json['sync_status'] == 1 || json['sync_status'] == true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Converts the MealEntry to a JSON map for local storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'date': date,
      'meal_type': mealType,
      'food_item_id': foodItemId,
      'custom_name': customName,
      'quantity': quantity,
      'total_calories': totalCalories,
      'total_protein': totalProtein,
      'total_carbs': totalCarbs,
      'total_fats': totalFats,
      'sync_status': syncStatus ? 1 : 0,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Converts the MealEntry to a JSON map for Supabase (boolean sync_status)
  Map<String, dynamic> toSupabaseJson() {
    return {
      'id': id,
      'user_id': userId,
      'date': date,
      'meal_type': mealType,
      'food_item_id': foodItemId,
      'custom_name': customName,
      'quantity': quantity,
      'total_calories': totalCalories,
      'total_protein': totalProtein,
      'total_carbs': totalCarbs,
      'total_fats': totalFats,
      'sync_status': true,
    };
  }

  /// Creates a copy with modified fields
  MealEntry copyWith({
    String? id,
    String? userId,
    String? date,
    String? mealType,
    String? foodItemId,
    String? customName,
    double? quantity,
    double? totalCalories,
    double? totalProtein,
    double? totalCarbs,
    double? totalFats,
    bool? syncStatus,
  }) {
    return MealEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      mealType: mealType ?? this.mealType,
      foodItemId: foodItemId ?? this.foodItemId,
      customName: customName ?? this.customName,
      quantity: quantity ?? this.quantity,
      totalCalories: totalCalories ?? this.totalCalories,
      totalProtein: totalProtein ?? this.totalProtein,
      totalCarbs: totalCarbs ?? this.totalCarbs,
      totalFats: totalFats ?? this.totalFats,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  @override
  String toString() =>
      'MealEntry(name: $displayName, type: $mealType, cal: $totalCalories)';
}
