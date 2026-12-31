import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/food_item_model.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/screens/main_app/add_food_manual_screen.dart';
import 'package:ai_calorie_tracker/screens/main_app/ai_scan_screen.dart';
import 'package:ai_calorie_tracker/widgets/sync_status_banner.dart';

class FoodJournalScreen extends StatefulWidget {
  const FoodJournalScreen({super.key});

  @override
  State<FoodJournalScreen> createState() => _FoodJournalScreenState();
}

class _FoodJournalScreenState extends State<FoodJournalScreen> {
  DateTime _selectedDate = DateTime.now();

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  static const List<_MealSectionMeta> _sections = [
    _MealSectionMeta(
      title: 'Sarapan',
      icon: Icons.wb_sunny_outlined,
      iconColor: AppColors.primary,
      iconBg: AppColors.primaryLight,
    ),
    _MealSectionMeta(
      title: 'Makan Siang',
      icon: Icons.light_mode_outlined,
      iconColor: AppColors.carbsOrange,
      iconBg: AppColors.carbsLight,
    ),
    _MealSectionMeta(
      title: 'Makan Malam',
      icon: Icons.nights_stay_outlined,
      iconColor: AppColors.textSecondary,
      iconBg: AppColors.background,
    ),
    _MealSectionMeta(
      title: 'Camilan',
      icon: Icons.local_cafe_outlined,
      iconColor: AppColors.primary,
      iconBg: AppColors.primaryLight,
    ),
  ];

  Future<void> _confirmDeleteFood(AppState state, FoodItemModel food) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Hapus Catatan Makanan',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Hapus "${food.name}" (${food.calories} kcal) dari jurnal?',
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dangerRed,
              minimumSize: const Size(100, 42),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await state.deleteFood(food.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${food.name} dihapus dari Food Journal.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final String selectedIso = AppState.formatIsoDate(_selectedDate);
    final List<FoodItemModel> dayLogs = state.foodLogsForDate(selectedIso);
    final int dayCalories = dayLogs.fold(0, (sum, item) => sum + item.calories);
    final String consumedText = UserProfileModel.formatNumber(dayCalories);
    final String targetText = UserProfileModel.formatNumber(
      state.targetCalories,
    );
    final String dateHeader = AppState.formatFullIndonesianDate(_selectedDate);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => state.syncFromBackend(),
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Judul & Kalori Harian
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Food Journal',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$dateHeader • $consumedText / $targetText kcal',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Pilih tanggal jurnal',
                    onPressed: _pickDate,
                    icon: const Icon(
                      Icons.calendar_today_outlined,
                      size: 19,
                      color: AppColors.textPrimary,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const SyncStatusBanner(),

              // Dua Tombol Aksi (Foto AI & + Tambah Manual)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AiScanScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                      ),
                      icon: const Icon(Icons.camera_alt_outlined, size: 19),
                      label: const Text('Foto AI'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddFoodManualScreen(
                              targetLocalDate: selectedIso,
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text('Tambah Manual'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 4 Kartu Kategori Waktu Makan
              ..._sections.map((section) {
                final List<FoodItemModel> items = dayLogs
                    .where((item) => item.mealCategory == section.title)
                    .toList();
                final int sectionCalories = items.fold(
                  0,
                  (sum, item) => sum + item.calories,
                );

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: section.iconBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                section.icon,
                                size: 18,
                                color: section.iconColor,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                section.title,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              '$sectionCalories kcal',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: sectionCalories > 0
                                    ? AppColors.carbsOrange
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1, color: AppColors.border),
                        const SizedBox(height: 12),
                        if (items.isEmpty)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Belum ada catatan ${section.title.toLowerCase()}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AddFoodManualScreen(
                                        initialCategory: section.title,
                                        targetLocalDate: selectedIso,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text(
                                  '+ Catat',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          Column(
                            children: items.map((food) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            food.name,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            food.portion,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${food.calories} kcal',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Edit ${food.name}',
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => AddFoodManualScreen(
                                              existingItem: food,
                                            ),
                                          ),
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Hapus ${food.name}',
                                      onPressed: () =>
                                          _confirmDeleteFood(state, food),
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 18,
                                        color: AppColors.dangerRed,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _MealSectionMeta {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;

  const _MealSectionMeta({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
  });
}
