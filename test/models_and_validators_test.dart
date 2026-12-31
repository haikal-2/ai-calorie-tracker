import 'package:flutter_test/flutter_test.dart';
import 'package:ai_calorie_tracker/core/app_theme.dart';
import 'package:ai_calorie_tracker/core/input_validators.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/screens/tracking/progress_tracking_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('UserProfileModel BMR / TDEE / Calorie Target', () {
    test('calculates Mifflin-St Jeor BMR & TDEE accurately for male and female', () {
      final male = UserProfileModel(
        name: 'Andi',
        email: 'andi@example.com',
        age: 30,
        gender: 'Pria',
        heightCm: 175,
        weightKg: 70,
        activityLevel: 'Cukup Aktif',
        goal: 'Menurunkan Berat Badan',
      );
      // BMR = 10*70 + 6.25*175 - 5*30 + 5 = 700 + 1093.75 - 150 + 5 = 1648.75 -> 1649
      expect(male.bmr, 1649);
      // TDEE = (1649 * 1.55).round() = 2556
      expect(male.tdee, 2556);
      expect(male.dailyCalorieTarget, 2106);

      final female = UserProfileModel(
        name: 'Sari',
        email: 'sari@example.com',
        age: 25,
        gender: 'Wanita',
        heightCm: 155,
        weightKg: 45,
        activityLevel: 'Sangat Ringan',
        goal: 'Menurunkan Berat Badan',
      );
      // Enforces 1200 kcal safety floor
      expect(female.dailyCalorieTarget, greaterThanOrEqualTo(1200));
    });

    test('formats thousands with Indonesian dot separator', () {
      expect(UserProfileModel.formatNumber(2150), '2.150');
      expect(UserProfileModel.formatNumber(950), '950');
    });
  });

  group('ProgressTrackingScreen directional weight progress (F-23)', () {
    test('weight loss goal computes 0% when weight goes up and 50% halfway', () {
      expect(
        ProgressTrackingScreen.calculateProgressRatio(
          initialKg: 70,
          currentKg: 72,
          targetKg: 60,
        ),
        0.0,
      );
      expect(
        ProgressTrackingScreen.calculateProgressRatio(
          initialKg: 70,
          currentKg: 65,
          targetKg: 60,
        ),
        closeTo(0.5, 0.001),
      );
    });

    test('weight gain goal computes progress positively when gaining', () {
      expect(
        ProgressTrackingScreen.calculateProgressRatio(
          initialKg: 50,
          currentKg: 55,
          targetKg: 60,
        ),
        closeTo(0.5, 0.001),
      );
      expect(
        ProgressTrackingScreen.calculateProgressRatio(
          initialKg: 50,
          currentKg: 48,
          targetKg: 60,
        ),
        0.0,
      );
    });
  });

  group('InputValidators (F-30)', () {
    test('normalizes Indonesian decimal comma and enforces ranges', () {
      expect(InputValidators.parseDecimal('62,5'), 62.5);
      expect(InputValidators.validateWeightKg('62,5'), isNull);
      expect(InputValidators.validateWeightKg('25'), isNotNull);
      expect(InputValidators.validateWeightKg('350'), isNotNull);

      expect(InputValidators.validateHeightCm('165,5'), isNull);
      expect(InputValidators.validateHeightCm('90'), isNotNull);
    });

    test('accepts valid emails with +tag and long TLDs', () {
      expect(
        InputValidators.validateEmail('user+diet@kelompokkeren.online'),
        isNull,
      );
      expect(InputValidators.validateEmail('invalid-email'), isNotNull);
    });

    test('enforces calorie upper bound and non-negative macros', () {
      expect(InputValidators.validateCalories('450'), isNull);
      expect(InputValidators.validateCalories('0'), isNotNull);
      expect(InputValidators.validateCalories('15000'), isNotNull);

      expect(InputValidators.validateOptionalMacro(''), isNull);
      expect(InputValidators.validateOptionalMacro('0'), isNull);
      expect(InputValidators.validateOptionalMacro('-5'), isNotNull);
      expect(InputValidators.validateOptionalMacro('1200'), isNotNull);
    });
  });

  test('AppTheme provides both light and dark themes (F-32)', () {
    expect(AppTheme.lightTheme.brightness, Brightness.light);
    expect(AppTheme.darkTheme.brightness, Brightness.dark);
  });
}
