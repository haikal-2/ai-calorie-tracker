import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';

typedef PermissionStatusFetcher = Future<PermissionStatus> Function(Permission);
typedef PermissionRequester = Future<PermissionStatus> Function(Permission);
typedef AppSettingsOpener = Future<bool> Function();

class PermissionService {
  PermissionService({
    PermissionStatusFetcher? statusFetcher,
    PermissionRequester? requester,
    AppSettingsOpener? settingsOpener,
  }) : _statusFetcher = statusFetcher ?? _defaultStatusFetcher,
       _requester = requester ?? _defaultRequester,
       _settingsOpener = settingsOpener ?? openAppSettings;

  static final PermissionService instance = PermissionService();

  final PermissionStatusFetcher _statusFetcher;
  final PermissionRequester _requester;
  final AppSettingsOpener _settingsOpener;

  static Future<PermissionStatus> _defaultStatusFetcher(
    Permission permission,
  ) => permission.status;

  static Future<PermissionStatus> _defaultRequester(Permission permission) =>
      permission.request();

  Future<bool> ensureCameraPermission(BuildContext context) {
    return _ensurePermission(
      context: context,
      permission: Permission.camera,
      title: 'Izin Kamera Diperlukan',
      rationale:
          'AI Calorie Tracker membutuhkan akses kamera untuk memotret makanan dan menghitung estimasi kalori secara otomatis. Anda tetap dapat memilih foto dari galeri tanpa izin kamera.',
      deniedMessage:
          'Izin kamera ditolak permanen. Buka Pengaturan perangkat untuk mengaktifkan akses kamera.',
    );
  }

  Future<bool> ensureNotificationPermission(BuildContext context) {
    return _ensurePermission(
      context: context,
      permission: Permission.notification,
      title: 'Izin Notifikasi Diperlukan',
      rationale:
          'Aktifkan izin notifikasi agar aplikasi dapat mengirim pengingat jadwal sarapan, makan siang, makan malam, dan minum air harian.',
      deniedMessage:
          'Izin notifikasi ditolak permanen. Buka Pengaturan perangkat untuk mengaktifkan notifikasi pengingat.',
    );
  }

  Future<bool> _ensurePermission({
    required BuildContext context,
    required Permission permission,
    required String title,
    required String rationale,
    required String deniedMessage,
  }) async {
    if (kIsWeb) return true;

    PermissionStatus status;
    try {
      status = await _statusFetcher(permission);
    } catch (_) {
      return false;
    }

    if (status.isGranted || status.isLimited) {
      return true;
    }

    if (!context.mounted) return false;

    if (status.isPermanentlyDenied || status.isRestricted) {
      await _showOpenSettingsDialog(
        context: context,
        title: title,
        message: deniedMessage,
      );
      return false;
    }

    final shouldProceed = await _showRationaleDialog(
      context: context,
      title: title,
      message: rationale,
    );
    if (!shouldProceed || !context.mounted) {
      return false;
    }

    PermissionStatus requested;
    try {
      requested = await _requester(permission);
    } catch (_) {
      return false;
    }

    if (requested.isGranted || requested.isLimited) {
      return true;
    }

    if (requested.isPermanentlyDenied && context.mounted) {
      await _showOpenSettingsDialog(
        context: context,
        title: title,
        message: deniedMessage,
      );
    }

    return false;
  }

  Future<bool> _showRationaleDialog({
    required BuildContext context,
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: Text(
            message,
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: AppColors.of(dialogContext).textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(110, 42),
              ),
              child: const Text('Lanjutkan'),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<void> _showOpenSettingsDialog({
    required BuildContext context,
    required String title,
    required String message,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: Text(
            message,
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: AppColors.of(dialogContext).textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Nanti'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await _settingsOpener();
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(130, 42),
              ),
              child: const Text('Buka Pengaturan'),
            ),
          ],
        );
      },
    );
  }
}
