import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/widgets/sync_status_banner.dart';

class WaterTrackerScreen extends StatelessWidget {
  const WaterTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final int filledGlasses = state.waterGlasses.clamp(0, 8);
    final double waterProgress =
    (state.waterMl / state.waterTargetMl).clamp(0.0, 1.0);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => state.syncFromBackend(),
          color: AppColors.of(context).waterBlue,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // Header
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Kembali',
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: AppColors.of(context).textPrimary,
                      ),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        backgroundColor: AppColors.of(context).surface,
                        side: BorderSide(color: AppColors.of(context).border),
                      ),
                    ),
                    const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Water Tracker',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.of(context).textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Target harian ${UserProfileModel.formatNumber(state.waterTargetMl)} ml (8 gelas)',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.of(context).textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const SyncStatusBanner(),

              // Kartu Biru Progres Air Minum & 8 Ikon Gelas
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.of(context).waterLight,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppColors.of(context).waterBlue.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.of(context).waterButton,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.water_drop_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Sudah Diminum Hari Ini',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.of(context).waterBlue,
                      ),
                    ),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: UserProfileModel.formatNumber(state.waterMl),
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: AppColors.of(context).textPrimary,
                            ),
                          ),
                          TextSpan(
                            text:
                            ' / ${UserProfileModel.formatNumber(state.waterTargetMl)} ml',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.of(context).textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: waterProgress,
                        minHeight: 8,
                        backgroundColor: AppColors.of(context).surface,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.of(context).waterBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Grid 8 Gelas (4 kolom x 2 baris)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 8,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 1.5,
                      ),
                      itemBuilder: (context, index) {
                        final bool isFilled = index < filledGlasses;
                        return Container(
                          decoration: BoxDecoration(
                            color: isFilled
                                ? AppColors.of(context).waterButton
                                : AppColors.of(context).surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isFilled
                                  ? AppColors.of(context).waterButton
                                  : AppColors.of(context).waterBlue.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Icon(
                            Icons.local_drink_rounded,
                            size: 20,
                            color:
                            isFilled ? Colors.white : AppColors.of(context).waterBlue,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Dua Tombol Tambah (+250 ml & +500 ml)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          state.addWater(250, label: 'Gelas Sedang'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 19),
                      label: const Text(
                        '+250 ml (1 Gelas)',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          state.addWater(500, label: 'Botol Minum'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        backgroundColor: AppColors.of(context).waterLight,
                        foregroundColor: AppColors.of(context).waterBlue,
                        side: BorderSide(
                          color: AppColors.of(context).waterBlue.withValues(alpha: 0.35),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 19),
                      label: const Text(
                        '+500 ml (1 Botol)',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Kartu Riwayat Minum Hari Ini
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.of(context).surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.of(context).border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Riwayat Minum Hari Ini',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.of(context).textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Divider(height: 1, color: AppColors.of(context).border),
                    const SizedBox(height: 12),
                    if (state.todayWaterLogs.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Belum ada catatan minum hari ini. Tekan +250 ml atau +500 ml untuk mulai mencatat.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.of(context).textSecondary,
                          ),
                        ),
                      )
                    else
                      ...state.todayWaterLogs.map((log) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${log.time} • ${log.label}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.of(context).textSecondary,
                                  ),
                                ),
                              ),
                              Text(
                                '+${log.amountMl} ml',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.of(context).waterBlue,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Hapus catatan air',
                                onPressed: () async {
                                  await state.deleteWater(log.id);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Catatan +${log.amountMl} ml dihapus.',
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: AppColors.of(context).dangerRed,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
