import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/core/app_theme.dart';
import 'package:ai_calorie_tracker/screens/auth/login_screen.dart';
import 'package:ai_calorie_tracker/screens/main_app/main_nav_screen.dart';

double _relativeLuminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double _contrastRatio(Color a, Color b) {
  final la = _relativeLuminance(a);
  final lb = _relativeLuminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Light and Dark palettes meet WCAG AA 4.5:1 text contrast', () {
    for (final entry in {
      'light': AppPalette.light,
      'dark': AppPalette.dark,
    }.entries) {
      final name = entry.key;
      final p = entry.value;

      expect(
        _contrastRatio(p.textPrimary, p.background),
        greaterThanOrEqualTo(4.5),
        reason: '$name textPrimary vs background',
      );
      expect(
        _contrastRatio(p.textPrimary, p.surface),
        greaterThanOrEqualTo(4.5),
        reason: '$name textPrimary vs surface',
      );
      expect(
        _contrastRatio(p.textSecondary, p.background),
        greaterThanOrEqualTo(4.5),
        reason: '$name textSecondary vs background',
      );
      expect(
        _contrastRatio(p.textSecondary, p.surface),
        greaterThanOrEqualTo(4.5),
        reason: '$name textSecondary vs surface',
      );
      expect(
        _contrastRatio(p.primary, p.surface),
        greaterThanOrEqualTo(4.5),
        reason: '$name primary vs surface',
      );
      expect(
        _contrastRatio(p.primary, p.primaryLight),
        greaterThanOrEqualTo(4.5),
        reason: '$name primary vs primaryLight',
      );
      expect(
        _contrastRatio(Colors.white, p.primaryButton),
        greaterThanOrEqualTo(4.5),
        reason: '$name white vs primaryButton',
      );
      expect(
        _contrastRatio(Colors.white, p.waterButton),
        greaterThanOrEqualTo(4.5),
        reason: '$name white vs waterButton',
      );
      expect(
        _contrastRatio(p.waterBlue, p.waterLight),
        greaterThanOrEqualTo(4.5),
        reason: '$name waterBlue vs waterLight',
      );
      expect(
        _contrastRatio(p.carbsOrange, p.carbsLight),
        greaterThanOrEqualTo(4.5),
        reason: '$name carbsOrange vs carbsLight',
      );
      expect(
        _contrastRatio(p.dangerRed, p.dangerLight),
        greaterThanOrEqualTo(4.5),
        reason: '$name dangerRed vs dangerLight',
      );
    }
  });

  testWidgets('Key screens resolve dark AppPalette tokens properly', (
    tester,
  ) async {
    final state = AppState();
    await tester.pumpWidget(
      AppStateScope(
        appState: state,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          home: const MainNavScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final greetingFinder = find.text('Sisa Kalori Hari Ini');
    expect(greetingFinder, findsOneWidget);
    final greetingText = tester.widget<Text>(greetingFinder);
    expect(greetingText.style?.color, AppPalette.dark.textSecondary);

    final navBarText = tester.widget<Text>(find.text('Home'));
    expect(navBarText.style?.color, AppPalette.dark.primary);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: const LoginScreen(),
      ),
    );
    await tester.pump();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first))
          .scaffoldBackgroundColor,
      AppPalette.dark.background,
    );
    expect(scaffold.backgroundColor, AppPalette.dark.background);
  });

  testWidgets('DashboardScreen renders cleanly without overflow or wrap at 360px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await tester.pumpWidget(
      AppStateScope(
        appState: state,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          home: const MainNavScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final rekFinder = find.text('Rekomendasi');
    expect(rekFinder, findsOneWidget);
    final rekText = tester.widget<Text>(rekFinder);
    expect(rekText.maxLines, 1);
    expect(find.textContaining('👋'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
