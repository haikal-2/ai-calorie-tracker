class FoodItemModel {
  final String id;
  final String name;
  final String portion;
  final double servingSize;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String mealCategory; // 'Sarapan', 'Makan Siang', 'Makan Malam', 'Camilan'
  final String time;
  final String localDate; // YYYY-MM-DD
  final bool isAiDetected;

  const FoodItemModel({
    required this.id,
    required this.name,
    required this.portion,
    this.servingSize = 100,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.mealCategory,
    required this.time,
    this.localDate = '',
    this.isAiDetected = false,
  });

  FoodItemModel copyWith({
    String? id,
    String? name,
    String? portion,
    double? servingSize,
    int? calories,
    int? protein,
    int? carbs,
    int? fat,
    String? mealCategory,
    String? time,
    String? localDate,
    bool? isAiDetected,
  }) {
    return FoodItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      portion: portion ?? this.portion,
      servingSize: servingSize ?? this.servingSize,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      mealCategory: mealCategory ?? this.mealCategory,
      time: time ?? this.time,
      localDate: localDate ?? this.localDate,
      isAiDetected: isAiDetected ?? this.isAiDetected,
    );
  }

  Map<String, dynamic> toLocalJson() => {
    'id': id,
    'name': name,
    'portion': portion,
    'servingSize': servingSize,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
    'mealCategory': mealCategory,
    'time': time,
    'localDate': localDate,
    'isAiDetected': isAiDetected,
  };

  Map<String, dynamic> toBackendPayload({String timezoneId = 'Asia/Jakarta'}) =>
      {
        'foodId': null,
        'foodName': name,
        'quantity': 1,
        'servingSize': servingSize > 0 ? servingSize : 100,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'mealType': mealCategory,
        'inputMethod': 'manual',
        'consumedAt': DateTime.now().toUtc().toIso8601String(),
        'localDate': localDate.isNotEmpty
            ? localDate
            : DateTime.now().toIso8601String().substring(0, 10),
        'timezoneId': timezoneId,
      };

  factory FoodItemModel.fromJson(Map<String, dynamic> json) {
    final rawDate = (json['localDate'] as String?) ?? '';
    return FoodItemModel(
      id: (json['logId'] ?? json['id'] ?? '').toString(),
      name: (json['foodName'] ?? json['name'] ?? '').toString(),
      portion:
          (json['portion'] as String?) ??
          '${((json['servingSize'] as num?)?.toDouble() ?? 100).toStringAsFixed(0)} g',
      servingSize: (json['servingSize'] as num?)?.toDouble() ?? 100,
      calories: (json['calories'] as num?)?.round() ?? 0,
      protein: (json['protein'] as num?)?.round() ?? 0,
      carbs: (json['carbs'] as num?)?.round() ?? 0,
      fat: (json['fat'] as num?)?.round() ?? 0,
      mealCategory: (json['mealType'] ?? json['mealCategory'] ?? 'Sarapan')
          .toString(),
      time: (json['time'] as String?) ?? 'Tercatat',
      localDate: rawDate,
      isAiDetected:
          (json['isAiDetected'] as bool?) ?? (json['inputMethod'] == 'ai'),
    );
  }
}
