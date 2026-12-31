import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';

class SyncStatusBanner extends StatelessWidget {
  const SyncStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final bool hasError = state.lastError != null || state.isOffline;

    if (!state.isLoading && !hasError) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (state.isLoading) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: const LinearProgressIndicator(
              minHeight: 3,
              backgroundColor: AppColors.primaryLight,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (hasError) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: state.isOffline
                  ? AppColors.carbsLight
                  : AppColors.dangerLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: state.isOffline
                    ? AppColors.carbsOrange.withValues(alpha: 0.35)
                    : AppColors.dangerRed.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  state.isOffline
                      ? Icons.wifi_off_rounded
                      : Icons.error_outline_rounded,
                  size: 20,
                  color: state.isOffline
                      ? AppColors.carbsOrange
                      : AppColors.dangerRed,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.isOffline
                            ? 'Mode Offline'
                            : 'Sinkronisasi Bermasalah',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: state.isOffline
                              ? AppColors.carbsOrange
                              : AppColors.dangerRed,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        state.lastError ??
                            'Koneksi terputus. Menampilkan data tersimpan di perangkat.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textPrimary,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: state.isLoading
                                ? null
                                : () => state.syncFromBackend(),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              minimumSize: const Size(0, 34),
                              backgroundColor: AppColors.surface,
                              foregroundColor: AppColors.primary,
                            ),
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: const Text(
                              'Coba Lagi',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: state.clearError,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              minimumSize: const Size(0, 34),
                              foregroundColor: AppColors.textSecondary,
                            ),
                            child: const Text(
                              'Tutup',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}
