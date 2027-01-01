import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/food_item_model.dart';
import 'package:ai_calorie_tracker/screens/auth/splash_screen.dart';
import 'package:ai_calorie_tracker/screens/main_app/main_nav_screen.dart';
import 'package:ai_calorie_tracker/widgets/brand_logo_mark.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Newly registered user with empty data is eligible for guided tour', () async {
    final state = AppState();
    await state.markNewUserRegistered();
    await state.evaluateGuidedTourEligibility();

    expect(state.showGuidedTour, isTrue);

    await state.completeGuidedTour();
    expect(state.showGuidedTour, isFalse);

    // Even if evaluated again later, completed tour never shows again
    await state.evaluateGuidedTourEligibility();
    expect(state.showGuidedTour, isFalse);
  });

  test('Existing user or user with recorded food logs does NOT see guided tour', () async {
    final existing = AppState();
    await existing.markExistingUserSignedIn();
    await existing.evaluateGuidedTourEligibility();
    expect(existing.showGuidedTour, isFalse);

    final withData = AppState();
    await withData.markNewUserRegistered();
    await withData.addFood(
      FoodItemModel(
        id: 'f1',
        name: 'Nasi Uduk',
        portion: '1 porsi',
        calories: 350,
        protein: 10,
        carbs: 48,
        fat: 12,
        mealCategory: 'Sarapan',
        time: '07:30 WIB',
        localDate: withData.todayIsoDate,
      ),
    );
    await withData.evaluateGuidedTourEligibility();
    expect(withData.showGuidedTour, isFalse);
  });

  testWidgets('MainNavScreen shows interactive guided tour and executes real water action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await state.markNewUserRegistered();

    await tester.pumpWidget(
      AppStateScope(
        appState: state,
        child: const MaterialApp(home: MainNavScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Panduan 1 / 5'), findsOneWidget);
    expect(find.text('Pantau Sisa Kalori & Makro'), findsOneWidget);

    // Step 1 -> Step 2 (Catat Air Minum Cepat)
    await tester.tap(find.text('Lanjut'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Panduan 2 / 5'), findsOneWidget);
    expect(find.text('Catat Air Minum Cepat'), findsOneWidget);

    // Real action executes when advancing Step 2
    await tester.tap(find.text('Lanjut'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(state.waterMl, 250);
    expect(find.text('Panduan 3 / 5'), findsOneWidget);

    // User can skip and tour closes permanently
    await tester.tap(find.text('Lewati'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(state.showGuidedTour, isFalse);
    expect(find.text('Panduan 3 / 5'), findsNothing);
  });

  testWidgets('SplashScreen renders seamless BrandLogoMark', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    expect(find.byType(BrandLogoMark), findsOneWidget);
    expect(find.text('AI Calorie Tracker'), findsOneWidget);
  });
}
