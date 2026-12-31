import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/screens/auth/register_screen.dart';
import 'package:ai_calorie_tracker/screens/profile/user_profile_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('RegisterScreen terms checkbox defaults to unchecked', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));

    final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
    expect(checkbox.value, isFalse);
  });

  testWidgets(
    'UserProfileScreen displays Kebijakan Privasi and opens legal document',
    (tester) async {
      final appState = AppState();
      await tester.pumpWidget(
        AppStateScope(
          appState: appState,
          child: const MaterialApp(
            home: Scaffold(body: UserProfileScreen()),
          ),
        ),
      );

      final privacyTile = find.text('Kebijakan Privasi');
      await tester.ensureVisible(privacyTile);
      await tester.tap(privacyTile);
      await tester.pumpAndSettle();

      expect(find.text('1. Data yang Kami Kumpulkan'), findsOneWidget);
    },
  );
}
