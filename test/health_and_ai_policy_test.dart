import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/screens/main_app/calorie_estimation_screen.dart';
import 'package:ai_calorie_tracker/screens/onboarding_setup/calorie_calculation_screen.dart';

void main() {
  testWidgets(
    'CalorieCalculationScreen displays non-medical health disclaimer',
    (tester) async {
      final profile = UserProfileModel(
        name: 'Budi',
        email: 'budi@example.com',
        age: 28,
        gender: 'Pria',
        heightCm: 172,
        weightKg: 70,
        activityLevel: 'Cukup Aktif',
      );

      await tester.pumpWidget(
        MaterialApp(home: CalorieCalculationScreen(profile: profile)),
      );

      expect(find.text('Penyangkalan Kesehatan & Nutrisi'), findsOneWidget);
    },
  );

  testWidgets(
    'CalorieEstimationScreen provides AI correction and report dialog',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: CalorieEstimationScreen(
            foodName: 'Nasi Goreng Ayam',
            basePortionLabel: '1 Piring (250 g)',
            baseCalories: 480,
            baseProtein: 18,
            baseCarbs: 62,
            baseFat: 16,
          ),
        ),
      );

      expect(find.text('Koreksi'), findsOneWidget);
      final reportButton = find.text('Laporkan Hasil AI Tidak Tepat');
      await tester.ensureVisible(reportButton);
      await tester.tap(reportButton);
      await tester.pumpAndSettle();

      expect(find.text('Laporkan Hasil AI'), findsOneWidget);
      expect(find.text('Kirim Laporan'), findsOneWidget);
    },
  );
}
