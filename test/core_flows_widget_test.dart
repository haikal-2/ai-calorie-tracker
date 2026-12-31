import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/food_item_model.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/screens/main_app/food_journal_screen.dart';
import 'package:ai_calorie_tracker/screens/onboarding_setup/weight_goal_screen.dart';
import 'package:ai_calorie_tracker/screens/tracking/calorie_history_screen.dart';
import 'package:ai_calorie_tracker/screens/tracking/progress_tracking_screen.dart';
import 'package:ai_calorie_tracker/screens/tracking/water_tracker_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'FoodJournalScreen uses live date without dummy 12 Des 2026 and deletes food',
    (tester) async {
      final state = AppState();
      await state.addFood(
        FoodItemModel(
          id: 'food_1',
          name: 'Soto Ayam',
          portion: '1 mangkuk',
          calories: 320,
          protein: 24,
          carbs: 30,
          fat: 10,
          mealCategory: 'Makan Siang',
          time: '12:15 WIB',
          localDate: state.todayIsoDate,
        ),
      );

      await tester.pumpWidget(
        AppStateScope(
          appState: state,
          child: const MaterialApp(home: Scaffold(body: FoodJournalScreen())),
        ),
      );

      expect(find.textContaining('12 Des 2026'), findsNothing);
      expect(find.text('Soto Ayam'), findsOneWidget);

      await tester.tap(find.byTooltip('Hapus Soto Ayam'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(state.foodLogs, isEmpty);
    },
  );

  testWidgets('CalorieHistoryScreen renders dynamic dates without dummy meals', (
    tester,
  ) async {
    final state = AppState();
    await tester.pumpWidget(
      AppStateScope(
        appState: state,
        child: const MaterialApp(home: CalorieHistoryScreen()),
      ),
    );

    expect(find.text('Des 2026'), findsNothing);
    expect(find.text('Bubur Ayam Komplit'), findsNothing);
    expect(find.text('Grafik Kalori 7 Hari'), findsOneWidget);
  });

  testWidgets('WaterTrackerScreen adds and deletes water entries', (
    tester,
  ) async {
    final state = AppState();
    await tester.pumpWidget(
      AppStateScope(
        appState: state,
        child: const MaterialApp(home: WaterTrackerScreen()),
      ),
    );

    expect(find.textContaining('Belum ada catatan minum'), findsOneWidget);
    await tester.tap(find.text('+250 ml (1 Gelas)'));
    await tester.pumpAndSettle();

    expect(state.waterMl, 250);
    final deleteBtn = find.byTooltip('Hapus catatan air');
    await tester.ensureVisible(deleteBtn);
    await tester.tap(deleteBtn);
    await tester.pumpAndSettle();

    expect(state.waterMl, 0);
  });

  testWidgets(
    'ProgressTrackingScreen validates invalid weight input in update dialog',
    (tester) async {
      final state = AppState();
      await tester.pumpWidget(
        AppStateScope(
          appState: state,
          child: const MaterialApp(home: ProgressTrackingScreen()),
        ),
      );

      final updateBtn = find.text('+ Perbarui Berat');
      await tester.ensureVisible(updateBtn);
      await tester.tap(updateBtn);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), '10');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(find.text('30–300 kg'), findsOneWidget);
    },
  );

  testWidgets(
    'WeightGoalScreen edit mode shows Edit Target and preserves initialWeightKg',
    (tester) async {
      final state = AppState();
      await state.updateProfile(
        UserProfileModel(
          name: 'Dina',
          email: 'dina@example.com',
          age: 26,
          gender: 'Wanita',
          heightCm: 162,
          weightKg: 65,
          activityLevel: 'Cukup Aktif',
          targetWeightKg: 58,
        ),
      );
      await state.updateCurrentWeight(62);
      expect(state.initialWeightKg, 65);

      await tester.pumpWidget(
        AppStateScope(
          appState: state,
          child: MaterialApp(
            home: WeightGoalScreen(profile: state.profile, isEditMode: true),
          ),
        ),
      );

      expect(find.text('Edit Target'), findsOneWidget);
      expect(find.text('Langkah 3/3'), findsNothing);
      expect(find.text('Simpan Target'), findsOneWidget);
    },
  );
}
