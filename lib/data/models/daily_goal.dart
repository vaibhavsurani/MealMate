/// ============================================================================
/// MealMate - Daily Goal Model
/// Represents a user's daily nutritional target for a specific date
/// ============================================================================

class DailyGoal {
  final String id;
  final String userId;
  final String date; // 'yyyy-MM-dd' format
  final double targetCalories;
  final double targetProtein;
  final double targetCarbs;
  final double targetFats;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DailyGoal({
    required this.id,
    required this.userId,
    required this.date,
    required this.targetCalories,
    required this.targetProtein,
    required this.targetCarbs,
    required this.targetFats,
    this.createdAt,
    this.updatedAt,
  });

  /// Creates a DailyGoal from a JSON map
  factory DailyGoal.fromJson(Map<String, dynamic> json) {
    return DailyGoal(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      date: json['date'] as String,
      targetCalories: (json['target_calories'] as num).toDouble(),
      targetProtein: (json['target_protein'] as num).toDouble(),
      targetCarbs: (json['target_carbs'] as num).toDouble(),
      targetFats: (json['target_fats'] as num).toDouble(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Converts the DailyGoal to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'date': date,
      'target_calories': targetCalories,
      'target_protein': targetProtein,
      'target_carbs': targetCarbs,
      'target_fats': targetFats,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Creates a copy with modified fields
  DailyGoal copyWith({
    String? id,
    String? userId,
    String? date,
    double? targetCalories,
    double? targetProtein,
    double? targetCarbs,
    double? targetFats,
  }) {
    return DailyGoal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      targetCalories: targetCalories ?? this.targetCalories,
      targetProtein: targetProtein ?? this.targetProtein,
      targetCarbs: targetCarbs ?? this.targetCarbs,
      targetFats: targetFats ?? this.targetFats,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  @override
  String toString() =>
      'DailyGoal(date: $date, cal: $targetCalories, p: $targetProtein, c: $targetCarbs, f: $targetFats)';
}
