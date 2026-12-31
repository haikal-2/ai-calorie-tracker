import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:ai_calorie_tracker/services/notification_service.dart';
import 'package:ai_calorie_tracker/services/permission_service.dart';

void main() {
  testWidgets(
    'PermissionService shows rationale dialog and requests permission on Lanjutkan',
    (tester) async {
      var requested = false;
      final service = PermissionService(
        statusFetcher: (_) async => PermissionStatus.denied,
        requester: (_) async {
          requested = true;
          return PermissionStatus.granted;
        },
      );

      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  result = await service.ensureCameraPermission(context);
                },
                child: const Text('Minta Izin'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Minta Izin'));
      await tester.pumpAndSettle();

      expect(find.text('Izin Kamera Diperlukan'), findsOneWidget);
      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();

      expect(requested, isTrue);
      expect(result, isTrue);
    },
  );

  testWidgets(
    'PermissionService shows Buka Pengaturan dialog when permanently denied',
    (tester) async {
      var openedSettings = false;
      final service = PermissionService(
        statusFetcher: (_) async => PermissionStatus.permanentlyDenied,
        settingsOpener: () async {
          openedSettings = true;
          return true;
        },
      );

      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  result = await service.ensureNotificationPermission(context);
                },
                child: const Text('Cek Notifikasi'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Cek Notifikasi'));
      await tester.pumpAndSettle();

      expect(find.text('Buka Pengaturan'), findsOneWidget);
      await tester.tap(find.text('Buka Pengaturan'));
      await tester.pumpAndSettle();

      expect(openedSettings, isTrue);
      expect(result, isFalse);
    },
  );

  test('NotificationService.nextInstanceOfTime advances past times to tomorrow', () {
    tz_data.initializeTimeZones();
    final jakarta = tz.getLocation('Asia/Jakarta');
    final now = tz.TZDateTime(jakarta, 2026, 6, 15, 10, 0);

    final morningNext = NotificationService.nextInstanceOfTime(7, 30, now: now);
    expect(morningNext.day, 16);
    expect(morningNext.hour, 7);
    expect(morningNext.minute, 30);

    final lunchNext = NotificationService.nextInstanceOfTime(12, 30, now: now);
    expect(lunchNext.day, 15);
    expect(lunchNext.hour, 12);
    expect(lunchNext.minute, 30);
  });
}
