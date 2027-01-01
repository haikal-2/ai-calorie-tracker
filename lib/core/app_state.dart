import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_config.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/models/food_item_model.dart';
import 'package:ai_calorie_tracker/services/api_client.dart';
import 'package:ai_calorie_tracker/services/auth_service.dart';
import 'package:ai_calorie_tracker/services/local_storage_service.dart';

class WaterLogEntry {
  final String id;
  final String time;
  final String label;
  final int amountMl;
  final String localDate;

  const WaterLogEntry({
    required this.id,
    required this.time,
    required this.label,
    required this.amountMl,
    required this.localDate,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'time': time,
    'label': label,
    'amountMl': amountMl,
    'localDate': localDate,
  };

  factory WaterLogEntry.fromJson(Map<String, dynamic> json) {
    return WaterLogEntry(
      id: (json['waterLogId'] ?? json['id'] ?? '').toString(),
      time: (json['time'] as String?) ?? _formatTimestamp(json['consumedAt']),
      label: (json['label'] as String?) ?? 'Air Putih',
      amountMl: (json['amountMl'] as num?)?.round() ?? 0,
      localDate:
          (json['localDate'] as String?) ?? AppState.formatIsoDate(DateTime.now()),
    );
  }
}

class WeightLogEntry {
  final String id;
  final String date;
  final String localDate;
  final String note;
  final double weightKg;

  const WeightLogEntry({
    required this.id,
    required this.date,
    required this.localDate,
    required this.note,
    required this.weightKg,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date,
    'localDate': localDate,
    'note': note,
    'weightKg': weightKg,
  };

  factory WeightLogEntry.fromJson(Map<String, dynamic> json) {
    final iso =
        (json['localDate'] as String?) ?? AppState.formatIsoDate(DateTime.now());
    return WeightLogEntry(
      id: (json['weightId'] ?? json['id'] ?? '').toString(),
      date: (json['date'] as String?) ?? AppState.formatShortIndonesianDate(iso),
      localDate: iso,
      note: (json['note'] as String?) ?? 'Catatan berat badan',
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0,
    );
  }
}

class PlannedMealItem {
  final String mealType;
  final String foodName;
  final String portion;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;

  const PlannedMealItem({
    required this.mealType,
    required this.foodName,
    required this.portion,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  Map<String, dynamic> toJson() => {
    'mealType': mealType,
    'foodName': foodName,
    'portion': portion,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
  };

  factory PlannedMealItem.fromJson(Map<String, dynamic> json) {
    return PlannedMealItem(
      mealType: (json['mealType'] as String?) ?? 'Sarapan',
      foodName: (json['foodName'] as String?) ?? '',
      portion: (json['portion'] as String?) ?? '1 porsi',
      calories: (json['calories'] as num?)?.round() ?? 0,
      protein: (json['protein'] as num?)?.round() ?? 0,
      carbs: (json['carbs'] as num?)?.round() ?? 0,
      fat: (json['fat'] as num?)?.round() ?? 0,
    );
  }
}

class MealPlanEntry {
  final String id;
  final String date;
  final List<PlannedMealItem> meals;
  final int totalCalories;

  const MealPlanEntry({
    required this.id,
    required this.date,
    required this.meals,
    required this.totalCalories,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date,
    'meals': meals.map((m) => m.toJson()).toList(),
    'totalCalories': totalCalories,
  };

  factory MealPlanEntry.fromJson(Map<String, dynamic> json) {
    final rawMeals = (json['meals'] as List?) ?? [];
    return MealPlanEntry(
      id: (json['mealPlanId'] ?? json['id'] ?? '').toString(),
      date: (json['date'] as String?) ?? AppState.formatIsoDate(DateTime.now()),
      meals: rawMeals
          .whereType<Map<String, dynamic>>()
          .map(PlannedMealItem.fromJson)
          .toList(),
      totalCalories: (json['totalCalories'] as num?)?.round() ?? 0,
    );
  }
}

class FoodRecommendationItem {
  final String id;
  final String foodName;
  final String description;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String reason;
  final String mealType;

  const FoodRecommendationItem({
    required this.id,
    required this.foodName,
    required this.description,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.reason,
    this.mealType = 'Makan Siang',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'foodName': foodName,
    'description': description,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
    'reason': reason,
    'mealType': mealType,
  };

  factory FoodRecommendationItem.fromJson(Map<String, dynamic> json) {
    return FoodRecommendationItem(
      id: (json['recommendationId'] ?? json['id'] ?? '').toString(),
      foodName: (json['foodName'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      calories: (json['calories'] as num?)?.round() ?? 0,
      protein: (json['protein'] as num?)?.round() ?? 0,
      carbs: (json['carbs'] as num?)?.round() ?? 0,
      fat: (json['fat'] as num?)?.round() ?? 0,
      reason: (json['reason'] as String?) ?? '',
      mealType: (json['mealType'] as String?) ?? 'Makan Siang',
    );
  }
}

String _formatTimestamp(dynamic raw) {
  if (raw is String) {
    final parsed = DateTime.tryParse(raw)?.toLocal();
    if (parsed != null) {
      return '${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')} WIB';
    }
  }
  final now = DateTime.now();
  return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB';
}

class AppState extends ChangeNotifier {
  AppState({ApiClient? apiClient, LocalStorageService? storage})
    : _api = apiClient ?? ApiClient.instance,
      _storage = storage ?? LocalStorageService.instance;

  final ApiClient _api;
  final LocalStorageService _storage;

  UserProfileModel profile = UserProfileModel(
    name: '',
    email: '',
    age: 25,
    gender: 'Wanita',
    heightCm: 165,
    weightKg: 60.0,
    activityLevel: 'Cukup Aktif',
    goal: 'Mempertahankan Berat Badan',
    targetWeightKg: 60.0,
  );

  bool isLoading = false;
  bool isOffline = false;
  bool sessionExpired = false;
  bool showGuidedTour = false;
  int _tourTriggerId = 0;
  int get tourTriggerId => _tourTriggerId;
  String? lastError;

  final List<WaterLogEntry> waterLogs = [];
  final List<WeightLogEntry> weightLogs = [];
  final List<FoodItemModel> foodLogs = [];
  final List<MealPlanEntry> mealPlans = [];
  final List<FoodRecommendationItem> recommendations = [];

  static String formatIsoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String formatShortIndonesianDate(String isoDate) {
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return isoDate;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
  }

  static String formatFullIndonesianDate(DateTime dt) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String get todayIsoDate => formatIsoDate(DateTime.now());

  bool get reminderEnabled => profile.reminderEnabled;
  double get initialWeightKg => profile.initialWeightKg;
  int get waterTargetMl => profile.dailyWaterTargetMl;

  List<FoodItemModel> foodLogsForDate(String isoDate) {
    return foodLogs
        .where((f) => f.localDate.isEmpty || f.localDate == isoDate)
        .toList();
  }

  List<FoodItemModel> get todayFoodLogs => foodLogsForDate(todayIsoDate);

  List<WaterLogEntry> get todayWaterLogs =>
      waterLogs.where((w) => w.localDate == todayIsoDate).toList();

  int get waterMl =>
      todayWaterLogs.fold(0, (sum, item) => sum + item.amountMl);

  int get targetCalories => profile.dailyCalorieTarget;

  int get consumedCalories =>
      todayFoodLogs.fold(0, (sum, item) => sum + item.calories);

  int get remainingCalories {
    final diff = targetCalories - consumedCalories;
    return diff < 0 ? 0 : diff;
  }

  double get calorieProgress =>
      targetCalories > 0 ? (consumedCalories / targetCalories).clamp(0.0, 1.0) : 0;

  int get totalProtein =>
      todayFoodLogs.fold(0, (sum, item) => sum + item.protein);
  int get totalCarbs =>
      todayFoodLogs.fold(0, (sum, item) => sum + item.carbs);
  int get totalFat => todayFoodLogs.fold(0, (sum, item) => sum + item.fat);

  int get targetProtein => ((targetCalories * 0.23) / 4).round();
  int get targetCarbs => ((targetCalories * 0.45) / 4).round();
  int get targetFat => ((targetCalories * 0.30) / 9).round();

  int get waterGlasses => (waterMl / 250).floor();

  double get weightDifference => profile.weightKg - profile.initialWeightKg;

  bool get _canSyncBackend =>
      AppConfig.isBackendConfigured && AuthService.instance.isSignedIn;

  void clearError() {
    lastError = null;
    notifyListeners();
  }

  void _handleApiError(Object error) {
    if (error is ApiException) {
      lastError = error.message;
      isOffline = error.isNetworkError || error.isTimeout;
      if (error.isUnauthorized) {
        sessionExpired = true;
      }
    } else {
      lastError = 'Terjadi kesalahan saat menyinkronkan data.';
    }
  }

  Future<void> _saveToLocalCache() async {
    await _storage.saveJson('profile', profile.toJson());
    await _storage.saveJson(
      'foodLogs',
      foodLogs.map((e) => e.toLocalJson()).toList(),
    );
    await _storage.saveJson(
      'waterLogs',
      waterLogs.map((e) => e.toJson()).toList(),
    );
    await _storage.saveJson(
      'weightLogs',
      weightLogs.map((e) => e.toJson()).toList(),
    );
    await _storage.saveJson(
      'mealPlans',
      mealPlans.map((e) => e.toJson()).toList(),
    );
    await _storage.saveJson(
      'recommendations',
      recommendations.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> loadFromLocalCache() async {
    final cachedProfile = await _storage.readJson('profile');
    if (cachedProfile is Map<String, dynamic>) {
      profile = UserProfileModel.fromJson(cachedProfile);
    }

    final cachedFoods = await _storage.readJson('foodLogs');
    if (cachedFoods is List) {
      foodLogs
        ..clear()
        ..addAll(
          cachedFoods
              .whereType<Map<String, dynamic>>()
              .map(FoodItemModel.fromJson),
        );
    }

    final cachedWater = await _storage.readJson('waterLogs');
    if (cachedWater is List) {
      waterLogs
        ..clear()
        ..addAll(
          cachedWater
              .whereType<Map<String, dynamic>>()
              .map(WaterLogEntry.fromJson),
        );
    }

    final cachedWeights = await _storage.readJson('weightLogs');
    if (cachedWeights is List) {
      weightLogs
        ..clear()
        ..addAll(
          cachedWeights
              .whereType<Map<String, dynamic>>()
              .map(WeightLogEntry.fromJson),
        );
    }

    final cachedPlans = await _storage.readJson('mealPlans');
    if (cachedPlans is List) {
      mealPlans
        ..clear()
        ..addAll(
          cachedPlans
              .whereType<Map<String, dynamic>>()
              .map(MealPlanEntry.fromJson),
        );
    }

    final cachedRecs = await _storage.readJson('recommendations');
    if (cachedRecs is List) {
      recommendations
        ..clear()
        ..addAll(
          cachedRecs
              .whereType<Map<String, dynamic>>()
              .map(FoodRecommendationItem.fromJson),
        );
    }

    final authUser = AuthService.instance.currentUser;
    if (authUser != null) {
      if (profile.email.isEmpty && authUser.email != null) {
        profile.email = authUser.email!;
      }
      if (profile.name.isEmpty && (authUser.displayName ?? '').isNotEmpty) {
        profile.name = authUser.displayName!;
      }
    }

    notifyListeners();
  }

  Future<void> syncFromBackend() async {
    isLoading = true;
    lastError = null;
    sessionExpired = false;
    notifyListeners();

    await loadFromLocalCache();

    if (!_canSyncBackend) {
      isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final results = await Future.wait([
        _api.getProfile(),
        _api.getFoodLogs(),
        _api.getWaterLogs(),
        _api.getWeightHistory(),
        _api.getMealPlans(),
        _api.getRecommendations(),
      ]);

      final remoteProfile = results[0] as Map<String, dynamic>?;
      if (remoteProfile != null) {
        profile = UserProfileModel.fromJson(remoteProfile);
      }

      foodLogs
        ..clear()
        ..addAll(
          (results[1] as List<Map<String, dynamic>>).map(
            FoodItemModel.fromJson,
          ),
        );

      waterLogs
        ..clear()
        ..addAll(
          (results[2] as List<Map<String, dynamic>>).map(
            WaterLogEntry.fromJson,
          ),
        );

      weightLogs
        ..clear()
        ..addAll(
          (results[3] as List<Map<String, dynamic>>).map(
            WeightLogEntry.fromJson,
          ),
        );

      mealPlans
        ..clear()
        ..addAll(
          (results[4] as List<Map<String, dynamic>>).map(
            MealPlanEntry.fromJson,
          ),
        );

      recommendations
        ..clear()
        ..addAll(
          (results[5] as List<Map<String, dynamic>>).map(
            FoodRecommendationItem.fromJson,
          ),
        );

      isOffline = false;
      await _saveToLocalCache();
    } catch (e) {
      _handleApiError(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile(
    UserProfileModel newProfile, {
    bool isOnboarding = true,
  }) async {
    if (isOnboarding) {
      newProfile.initialWeightKg = newProfile.weightKg;
    }
    profile = newProfile;
    if (weightLogs.isEmpty) {
      weightLogs.insert(
        0,
        WeightLogEntry(
          id: 'initial_${DateTime.now().millisecondsSinceEpoch}',
          date: formatShortIndonesianDate(todayIsoDate),
          localDate: todayIsoDate,
          note: 'Berat awal',
          weightKg: newProfile.weightKg,
        ),
      );
    }
    notifyListeners();
    await _saveToLocalCache();

    if (!_canSyncBackend) return;
    try {
      final existing = await _api.getProfile();
      final payload = {
        'name': profile.name,
        'age': profile.age,
        'gender': profile.gender,
        'heightCm': profile.heightCm,
        'weightKg': profile.weightKg,
        'initialWeightKg': profile.initialWeightKg,
        'activityLevel': profile.activityLevel,
        'goal': profile.goal,
        'targetWeightKg': profile.targetWeightKg,
        'dailyWaterTargetMl': profile.dailyWaterTargetMl,
        'photoUrl': profile.photoUrl,
        'reminderEnabled': profile.reminderEnabled,
      };
      if (existing == null) {
        await _api.createProfile(payload);
      } else {
        await _api.updateProfile(payload);
      }
      await _api.syncDailyTarget(todayIsoDate);
      lastError = null;
      isOffline = false;
    } catch (e) {
      _handleApiError(e);
    }
    notifyListeners();
  }

  Future<void> saveEditedProfile({
    required String name,
    required int age,
    required String gender,
    required double heightCm,
    required double weightKg,
    required String activityLevel,
    String? photoUrl,
  }) async {
    profile.name = name;
    profile.age = age;
    profile.gender = gender;
    profile.heightCm = heightCm;
    profile.weightKg = weightKg;
    profile.activityLevel = activityLevel;
    if (photoUrl != null) {
      profile.photoUrl = photoUrl;
    }
    notifyListeners();
    await _saveToLocalCache();

    if (!_canSyncBackend) return;
    try {
      await _api.updateProfile({
        'name': name,
        'age': age,
        'gender': gender,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'activityLevel': activityLevel,
        'photoUrl': ?photoUrl,
      });
      await _api.syncDailyTarget(todayIsoDate);
      lastError = null;
      isOffline = false;
    } catch (e) {
      _handleApiError(e);
    }
    notifyListeners();
  }

  Future<void> toggleReminder() async {
    profile.reminderEnabled = !profile.reminderEnabled;
    notifyListeners();
    await _saveToLocalCache();

    if (!_canSyncBackend) return;
    try {
      await _api.updateProfile({'reminderEnabled': profile.reminderEnabled});
    } catch (e) {
      _handleApiError(e);
      notifyListeners();
    }
  }

  Future<void> addFood(FoodItemModel food) async {
    final normalized = food.localDate.isEmpty
        ? food.copyWith(localDate: todayIsoDate)
        : food;
    foodLogs.insert(0, normalized);
    notifyListeners();
    await _saveToLocalCache();

    if (!_canSyncBackend) return;
    try {
      final created = await _api.createFoodLog(normalized.toBackendPayload());
      final remoteId = (created['logId'] ?? '').toString();
      if (remoteId.isNotEmpty) {
        final idx = foodLogs.indexWhere((e) => e.id == normalized.id);
        if (idx != -1) {
          foodLogs[idx] = normalized.copyWith(id: remoteId);
        }
      }
      lastError = null;
      isOffline = false;
      await _saveToLocalCache();
    } catch (e) {
      _handleApiError(e);
    }
    notifyListeners();
  }

  Future<void> updateFood(FoodItemModel updated) async {
    final idx = foodLogs.indexWhere((e) => e.id == updated.id);
    if (idx == -1) return;
    foodLogs[idx] = updated;
    notifyListeners();
    await _saveToLocalCache();

    if (!_canSyncBackend) return;
    try {
      await _api.updateFoodLog(updated.id, {
        'foodName': updated.name,
        'calories': updated.calories,
        'protein': updated.protein,
        'carbs': updated.carbs,
        'fat': updated.fat,
        'mealType': updated.mealCategory,
      });
      lastError = null;
    } catch (e) {
      _handleApiError(e);
      notifyListeners();
    }
  }

  Future<void> deleteFood(String id) async {
    foodLogs.removeWhere((e) => e.id == id);
    notifyListeners();
    await _saveToLocalCache();

    if (!_canSyncBackend) return;
    try {
      await _api.deleteFoodLog(id);
      lastError = null;
    } catch (e) {
      _handleApiError(e);
      notifyListeners();
    }
  }

  Future<void> addWater(int amountMl, {String label = 'Gelas Sedang'}) async {
    final now = DateTime.now();
    final timeText =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB';
    final localId = 'water_${now.millisecondsSinceEpoch}';
    final entry = WaterLogEntry(
      id: localId,
      time: timeText,
      label: label,
      amountMl: amountMl,
      localDate: todayIsoDate,
    );
    waterLogs.insert(0, entry);
    notifyListeners();
    await _saveToLocalCache();

    if (!_canSyncBackend) return;
    try {
      final created = await _api.createWaterLog({
        'amountMl': amountMl,
        'label': label,
        'consumedAt': now.toUtc().toIso8601String(),
        'localDate': todayIsoDate,
        'timezoneId': 'Asia/Jakarta',
      });
      final remoteId = (created['waterLogId'] ?? '').toString();
      if (remoteId.isNotEmpty) {
        final idx = waterLogs.indexWhere((e) => e.id == localId);
        if (idx != -1) {
          waterLogs[idx] = WaterLogEntry(
            id: remoteId,
            time: timeText,
            label: label,
            amountMl: amountMl,
            localDate: todayIsoDate,
          );
        }
      }
      lastError = null;
      await _saveToLocalCache();
    } catch (e) {
      _handleApiError(e);
    }
    notifyListeners();
  }

  Future<void> deleteWater(String id) async {
    waterLogs.removeWhere((e) => e.id == id);
    notifyListeners();
    await _saveToLocalCache();

    if (!_canSyncBackend) return;
    try {
      await _api.deleteWaterLog(id);
      lastError = null;
    } catch (e) {
      _handleApiError(e);
      notifyListeners();
    }
  }

  Future<void> updateCurrentWeight(double newWeight) async {
    final diff = newWeight - profile.weightKg;
    final String noteText = diff < 0
        ? 'Turun ${diff.abs().toStringAsFixed(1).replaceAll('.', ',')} kg dari catatan terakhir'
        : diff > 0
        ? 'Naik ${diff.toStringAsFixed(1).replaceAll('.', ',')} kg dari catatan terakhir'
        : 'Berat badan stabil';

    final now = DateTime.now();
    final isoDate = formatIsoDate(now);
    final localId = 'weight_${now.millisecondsSinceEpoch}';

    profile.weightKg = newWeight;
    weightLogs.insert(
      0,
      WeightLogEntry(
        id: localId,
        date: formatShortIndonesianDate(isoDate),
        localDate: isoDate,
        note: noteText,
        weightKg: newWeight,
      ),
    );
    notifyListeners();
    await _saveToLocalCache();

    if (!_canSyncBackend) return;
    try {
      final created = await _api.createWeightHistory({
        'weightKg': newWeight,
        'note': noteText,
        'recordedAt': now.toUtc().toIso8601String(),
        'localDate': isoDate,
        'timezoneId': 'Asia/Jakarta',
      });
      final remoteId = (created['weightId'] ?? '').toString();
      if (remoteId.isNotEmpty) {
        final idx = weightLogs.indexWhere((e) => e.id == localId);
        if (idx != -1) {
          weightLogs[idx] = WeightLogEntry(
            id: remoteId,
            date: formatShortIndonesianDate(isoDate),
            localDate: isoDate,
            note: noteText,
            weightKg: newWeight,
          );
        }
      }
      await _api.updateProfile({'weightKg': newWeight});
      lastError = null;
      await _saveToLocalCache();
    } catch (e) {
      _handleApiError(e);
    }
    notifyListeners();
  }

  Future<void> deleteWeightLog(String id) async {
    weightLogs.removeWhere((e) => e.id == id);
    if (weightLogs.isNotEmpty) {
      profile.weightKg = weightLogs.first.weightKg;
    }
    notifyListeners();
    await _saveToLocalCache();

    if (!_canSyncBackend) return;
    try {
      await _api.deleteWeightHistory(id);
      lastError = null;
    } catch (e) {
      _handleApiError(e);
      notifyListeners();
    }
  }

  Future<void> setMealPlans(List<MealPlanEntry> plans) async {
    mealPlans
      ..clear()
      ..addAll(plans);
    notifyListeners();
    await _saveToLocalCache();
  }

  Future<void> setRecommendations(List<FoodRecommendationItem> items) async {
    recommendations
      ..clear()
      ..addAll(items);
    notifyListeners();
    await _saveToLocalCache();
  }

  String get _tourUserKey {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid != null && uid.isNotEmpty) return uid;
    if (profile.email.isNotEmpty) return profile.email;
    return 'local_default';
  }

  Future<void> markNewUserRegistered() async {
    await _storage.setPendingNewUserTour(true);
    await _storage.setTourCompleted(_tourUserKey, false);
  }

  Future<void> markExistingUserSignedIn() async {
    await _storage.setPendingNewUserTour(false);
    showGuidedTour = false;
    notifyListeners();
  }

  Future<void> evaluateGuidedTourEligibility() async {
    final isPending = await _storage.isPendingNewUserTour();
    if (!isPending) return;

    final alreadyDone = await _storage.isTourCompleted(_tourUserKey);
    final hasRecordedData =
        foodLogs.isNotEmpty || waterLogs.isNotEmpty || weightLogs.length > 1;

    if (alreadyDone || hasRecordedData) {
      await _storage.setPendingNewUserTour(false);
      await _storage.setTourCompleted(_tourUserKey, true);
      showGuidedTour = false;
    } else {
      showGuidedTour = true;
      _tourTriggerId++;
    }
    notifyListeners();
  }

  Future<void> completeGuidedTour() async {
    showGuidedTour = false;
    await _storage.setPendingNewUserTour(false);
    await _storage.setTourCompleted(_tourUserKey, true);
    notifyListeners();
  }

  void replayGuidedTour() {
    showGuidedTour = true;
    _tourTriggerId++;
    notifyListeners();
  }

  Future<void> clearSession() async {
    foodLogs.clear();
    waterLogs.clear();
    weightLogs.clear();
    mealPlans.clear();
    recommendations.clear();
    profile = UserProfileModel(
      name: '',
      email: '',
      age: 25,
      gender: 'Wanita',
      heightCm: 165,
      weightKg: 60.0,
      activityLevel: 'Cukup Aktif',
      goal: 'Mempertahankan Berat Badan',
      targetWeightKg: 60.0,
    );
    lastError = null;
    sessionExpired = false;
    isOffline = false;
    showGuidedTour = false;
    await _storage.clearAll();
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope tidak ditemukan di widget tree');
    return scope!.notifier!;
  }
}
