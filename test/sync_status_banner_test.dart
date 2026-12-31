import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/screens/main_app/main_nav_screen.dart';
import 'package:ai_calorie_tracker/widgets/sync_status_banner.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('SyncStatusBanner displays offline error and clears on retry', (
    tester,
  ) async {
    final appState = AppState()
      ..isOffline = true
      ..lastError = 'Tidak dapat terhubung ke server. Periksa internet Anda.';

    await tester.pumpWidget(
      AppStateScope(
        appState: appState,
        child: const MaterialApp(
          home: Scaffold(body: SyncStatusBanner()),
        ),
      ),
    );

    expect(find.text('Mode Offline'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(appState.lastError, isNull);
  });

  testWidgets('SyncStatusBanner displays loading indicator during sync', (
    tester,
  ) async {
    final appState = AppState()..isLoading = true;

    await tester.pumpWidget(
      AppStateScope(
        appState: appState,
        child: const MaterialApp(
          home: Scaffold(body: SyncStatusBanner()),
        ),
      ),
    );

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('MainNavScreen prompts re-login dialog when session expires', (
    tester,
  ) async {
    final appState = AppState();

    await tester.pumpWidget(
      AppStateScope(
        appState: appState,
        child: const MaterialApp(home: MainNavScreen()),
      ),
    );
    await tester.pumpAndSettle();

    appState.sessionExpired = true;
    appState.notifyListeners();
    await tester.pumpAndSettle();

    expect(find.text('Sesi Berakhir'), findsOneWidget);
    expect(find.text('Masuk Kembali'), findsOneWidget);
  });
}
