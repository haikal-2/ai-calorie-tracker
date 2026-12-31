import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/food_item_model.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('AppState starts cleanly without dummy Nadya Putri data', () {
    final state = AppState();
    expect(state.profile.name, isEmpty);
    expect(state.foodLogs, isEmpty);
    expect(state.waterLogs, isEmpty);
    expect(state.weightLogs, isEmpty);
  });

  test('AppState persists profile, food, water, and weight across restarts', () async {
    final state1 = AppState();
    await state1.updateProfile(
      UserProfileModel(
        name: 'Budi Santoso',
        email: 'budi@example.com',
        age: 28,
        gender: 'Pria',
        heightCm: 172,
        weightKg: 75,
        activityLevel: 'Cukup Aktif',
        goal: 'Menurunkan Berat Badan',
        targetWeightKg: 68,
      ),
    );
    expect(state1.initialWeightKg, 75); // No fabricated +3.0 kg

    await state1.addFood(
      FoodItemModel(
        id: 'f1',
        name: 'Pepes Ikan',
        portion: '1 porsi',
        calories: 250,
        protein: 28,
        carbs: 4,
        fat: 12,
        mealCategory: 'Makan Siang',
        time: '12:00 WIB',
        localDate: state1.todayIsoDate,
      ),
    );
    await state1.addWater(500, label: 'Botol');
    await state1.updateCurrentWeight(74.2);

    // Simulate fresh app restart
    final state2 = AppState();
    await state2.loadFromLocalCache();

    expect(state2.profile.name, 'Budi Santoso');
    expect(state2.foodLogs.length, 1);
    expect(state2.foodLogs.first.name, 'Pepes Ikan');
    expect(state2.waterMl, 500);
    expect(state2.profile.weightKg, 74.2);
    expect(state2.weightLogs.first.localDate, state2.todayIsoDate);
  });
}
