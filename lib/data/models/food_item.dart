/// ============================================================================
/// MealMate - Food Item Model
/// Represents a food item from the dictionary with default nutritional values
/// ============================================================================

class FoodItem {
  final String id;
  final String name;
  final double defaultCalories;
  final double defaultProtein;
  final double defaultCarbs;
  final double defaultFats;
  final String? category;
  final DateTime? createdAt;

  const FoodItem({
    required this.id,
    required this.name,
    required this.defaultCalories,
    required this.defaultProtein,
    required this.defaultCarbs,
    required this.defaultFats,
    this.category,
    this.createdAt,
  });

  /// Creates a FoodItem from a JSON map (Supabase or local DB)
  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'] as String,
      name: json['name'] as String,
      defaultCalories: (json['default_calories'] as num).toDouble(),
      defaultProtein: (json['default_protein'] as num).toDouble(),
      defaultCarbs: (json['default_carbs'] as num).toDouble(),
      defaultFats: (json['default_fats'] as num).toDouble(),
      category: json['category'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  /// Converts the FoodItem to a JSON map for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'default_calories': defaultCalories,
      'default_protein': defaultProtein,
      'default_carbs': defaultCarbs,
      'default_fats': defaultFats,
      'category': category,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Creates a copy with modified fields
  FoodItem copyWith({
    String? id,
    String? name,
    double? defaultCalories,
    double? defaultProtein,
    double? defaultCarbs,
    double? defaultFats,
    String? category,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      defaultCalories: defaultCalories ?? this.defaultCalories,
      defaultProtein: defaultProtein ?? this.defaultProtein,
      defaultCarbs: defaultCarbs ?? this.defaultCarbs,
      defaultFats: defaultFats ?? this.defaultFats,
      category: category ?? this.category,
      createdAt: createdAt,
    );
  }

  @override
  String toString() => 'FoodItem(name: $name, cal: $defaultCalories)';
}
