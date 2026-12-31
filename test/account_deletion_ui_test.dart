import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/screens/profile/user_profile_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('UserProfileScreen opens Hapus Akun Permanen confirmation dialog', (
    tester,
  ) async {
    final appState = AppState();
    await tester.pumpWidget(
      AppStateScope(
        appState: appState,
        child: const MaterialApp(
          home: Scaffold(body: UserProfileScreen()),
        ),
      ),
    );

    final deleteMenu = find.text('Hapus Akun Permanen');
    await tester.ensureVisible(deleteMenu);
    await tester.tap(deleteMenu);
    await tester.pumpAndSettle();

    expect(find.text('Masukkan Kata Sandi Saat Ini'), findsOneWidget);
    expect(find.text('Info Hapus Akun via Web'), findsOneWidget);

    await tester.tap(find.text('Hapus Akun'));
    await tester.pumpAndSettle();

    expect(
      find.text('Centang kotak konfirmasi terlebih dahulu.'),
      findsOneWidget,
    );
  });
}
