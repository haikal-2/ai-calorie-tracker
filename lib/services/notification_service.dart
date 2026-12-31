import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class DailyReminderSchedule {
  final int id;
  final int hour;
  final int minute;
  final String title;
  final String body;

  const DailyReminderSchedule({
    required this.id,
    required this.hour,
    required this.minute,
    required this.title,
    required this.body,
  });
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String _channelId = 'daily_meal_water_reminders';
  static const String _channelName = 'Pengingat Makan & Minum';
  static const String _channelDescription =
      'Notifikasi pengingat harian untuk mencatat makanan dan minum air putih.';

  static const List<DailyReminderSchedule> defaultReminders = [
    DailyReminderSchedule(
      id: 101,
      hour: 7,
      minute: 30,
      title: 'Waktunya Sarapan',
      body: 'Catat sarapanmu hari ini untuk memulai target kalori harian.',
    ),
    DailyReminderSchedule(
      id: 102,
      hour: 12,
      minute: 30,
      title: 'Waktunya Makan Siang',
      body: 'Scan foto makanan dengan AI atau catat menu makan siangmu.',
    ),
    DailyReminderSchedule(
      id: 103,
      hour: 15,
      minute: 0,
      title: 'Pengingat Minum Air',
      body: 'Sudah cukup minum air putih hari ini? Tambahkan gelas airmu sekarang.',
    ),
    DailyReminderSchedule(
      id: 104,
      hour: 18,
      minute: 30,
      title: 'Waktunya Makan Malam',
      body: 'Pantau sisa kalori malam ini agar tetap selaras dengan targetmu.',
    ),
  ];

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _tzInitialized = false;

  void _ensureTimezoneInitialized() {
    if (_tzInitialized) return;
    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
    _tzInitialized = true;
  }

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    _ensureTimezoneInitialized();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    try {
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
  }

  static tz.TZDateTime nextInstanceOfTime(
    int hour,
    int minute, {
    tz.TZDateTime? now,
  }) {
    final current = now ?? tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      current.location,
      current.year,
      current.month,
      current.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(current)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> scheduleDailyReminders() async {
    if (kIsWeb) return;
    if (!_initialized) {
      await initialize();
    }
    if (!_initialized) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );

    for (final reminder in defaultReminders) {
      await _plugin.zonedSchedule(
        id: reminder.id,
        title: reminder.title,
        body: reminder.body,
        scheduledDate: nextInstanceOfTime(reminder.hour, reminder.minute),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> cancelAllReminders() async {
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {
      // Abaikan jika platform tidak mendukung notifikasi lokal
    }
  }

  Future<void> syncReminderState(bool enabled) async {
    if (enabled) {
      await scheduleDailyReminders();
    } else {
      await cancelAllReminders();
    }
  }
}
