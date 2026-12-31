class UserProfileModel {
  String name;
  String email;
  int age;
  String gender; // 'Wanita' atau 'Pria'
  double heightCm;
  double weightKg;
  double initialWeightKg;
  String activityLevel;
  String goal;
  double targetWeightKg;
  int dailyWaterTargetMl;
  String? photoUrl;
  bool reminderEnabled;

  UserProfileModel({
    required this.name,
    required this.email,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    this.goal = 'Menurunkan Berat Badan',
    double? targetWeightKg,
    double? initialWeightKg,
    this.dailyWaterTargetMl = 2000,
    this.photoUrl,
    this.reminderEnabled = true,
  }) : targetWeightKg = targetWeightKg ?? weightKg,
       initialWeightKg = initialWeightKg ?? weightKg;

  // Rumus BMR (Basal Metabolic Rate) Mifflin-St Jeor
  int get bmr {
    final double base = (10 * weightKg) + (6.25 * heightCm) - (5 * age);
    if (gender == 'Pria' || gender == 'Laki-laki') {
      return (base + 5).round();
    } else {
      return (base - 161).round();
    }
  }

  // Pengali berdasarkan tingkat aktivitas fisik
  double get activityMultiplier {
    switch (activityLevel) {
      case 'Sangat Ringan':
        return 1.2;
      case 'Aktivitas Ringan':
        return 1.375;
      case 'Cukup Aktif':
        return 1.55;
      case 'Sangat Aktif':
        return 1.725;
      default:
        return 1.55;
    }
  }

  // Total Daily Energy Expenditure (TDEE)
  int get tdee => (bmr * activityMultiplier).round();

  // Tambahan kalori dari faktor aktivitas fisik
  int get activityCalories => tdee - bmr;

  // Penyesuaian kalori berdasarkan target berat badan
  int get calorieAdjustment {
    switch (goal) {
      case 'Menurunkan Berat Badan':
        return -450;
      case 'Menaikkan Berat Badan':
        return 400;
      default:
        return 0;
    }
  }

  // Target kalori harian akhir (batas aman minimal 1.200 kcal)
  int get dailyCalorieTarget {
    final int result = tdee + calorieAdjustment;
    return result < 1200 ? 1200 : result;
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'age': age,
    'gender': gender,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'initialWeightKg': initialWeightKg,
    'activityLevel': activityLevel,
    'goal': goal,
    'targetWeightKg': targetWeightKg,
    'dailyWaterTargetMl': dailyWaterTargetMl,
    'photoUrl': photoUrl,
    'reminderEnabled': reminderEnabled,
  };

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final weight = (json['weightKg'] as num?)?.toDouble() ?? 60.0;
    return UserProfileModel(
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      age: (json['age'] as num?)?.toInt() ?? 25,
      gender: (json['gender'] as String?) ?? 'Wanita',
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? 165.0,
      weightKg: weight,
      initialWeightKg: (json['initialWeightKg'] as num?)?.toDouble() ?? weight,
      activityLevel: (json['activityLevel'] as String?) ?? 'Cukup Aktif',
      goal: (json['goal'] as String?) ?? 'Mempertahankan Berat Badan',
      targetWeightKg: (json['targetWeightKg'] as num?)?.toDouble() ?? weight,
      dailyWaterTargetMl: (json['dailyWaterTargetMl'] as num?)?.toInt() ?? 2000,
      photoUrl: json['photoUrl'] as String?,
      reminderEnabled: (json['reminderEnabled'] as bool?) ?? true,
    );
  }

  // Format angka ribuan dengan titik (contoh: 2114 -> 2.114)
  static String formatNumber(int number) {
    final String str = number.toString();
    final RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return str.replaceAllMapped(reg, (Match m) => '${m[1]}.');
  }
}
