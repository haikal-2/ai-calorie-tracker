import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/food_item_model.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/widgets/sync_status_banner.dart';

class CalorieHistoryScreen extends StatefulWidget {
  const CalorieHistoryScreen({super.key});

  @override
  State<CalorieHistoryScreen> createState() => _CalorieHistoryScreenState();
}

class _CalorieHistoryScreenState extends State<CalorieHistoryScreen> {
  int _selectedDayIndex = 6; // Hari ini (hari terakhir dari rentang 7 hari)

  static const List<String> _shortDays = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Ags',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  List<DateTime> _lastSevenDays() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final int targetCal = state.targetCalories;
    final List<DateTime> dates = _lastSevenDays();

    final List<List<FoodItemModel>> logsByDay = dates
        .map((dt) => state.foodLogsForDate(AppState.formatIsoDate(dt)))
        .toList();

    final List<int> dailyCalories = logsByDay
        .map((logs) => logs.fold(0, (sum, f) => sum + f.calories))
        .toList();

    final int activeDays = dailyCalories.where((c) => c > 0).length;
    final int totalWeekCal = dailyCalories.fold(0, (sum, c) => sum + c);
    final int avgCalories =
        activeDays > 0 ? (totalWeekCal / activeDays).round() : 0;

    final DateTime selectedDate = dates[_selectedDayIndex];
    final bool isToday = _selectedDayIndex == dates.length - 1;
    final int selectedTotalCal = dailyCalories[_selectedDayIndex];
    final List<FoodItemModel> displayedMeals = logsByDay[_selectedDayIndex];
    final String monthYearLabel =
        '${_shortMonths[selectedDate.month - 1]} ${selectedDate.year}';
    final String fullDateLabel =
        '${AppState.formatFullIndonesianDate(selectedDate)}${isToday ? ' (Hari Ini)' : ''}';

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => state.syncFromBackend(),
          color: AppColors.of(context).primary,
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
                        color: AppColors.of(context).textPrimary,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.of(context).surface,
                        side: BorderSide(color: AppColors.of(context).border),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Riwayat Kalori',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.of(context).textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.of(context).primaryLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        monthYearLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.of(context).primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const SyncStatusBanner(),

                // Pemilih Tanggal Horizontal (7 Hari Terakhir Dinamis)
                SizedBox(
                  height: 68,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: dates.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final dt = dates[index];
                      final bool isSelected = _selectedDayIndex == index;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedDayIndex = index;
                          });
                        },
                        child: Container(
                          width: 52,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.of(context).primaryButton
                                : AppColors.of(context).surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.of(context).primaryButton
                                  : AppColors.of(context).border,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _shortDays[dt.weekday - 1],
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white70
                                      : AppColors.of(context).textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${dt.day}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.of(context).textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // Kartu Grafik Kalori Mingguan
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.of(context).surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.of(context).border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Grafik Kalori 7 Hari',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.of(context).textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  avgCalories > 0
                                      ? 'Rata-rata ${UserProfileModel.formatNumber(avgCalories)} kcal / hari tercatat'
                                      : 'Belum ada data kalori minggu ini',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.of(context).textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.of(context).primaryLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Target ${UserProfileModel.formatNumber(targetCal)}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.of(context).primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Diagram Batang 7 Hari
                      SizedBox(
                        height: 145,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(dates.length, (index) {
                            final int cal = dailyCalories[index];
                            final bool isOverTarget = cal > targetCal;
                            final bool isSelected = _selectedDayIndex == index;
                            final double maxScale = (targetCal * 1.25)
                                .clamp(2000, 4000)
                                .toDouble();
                            final double barHeight = cal == 0
                                ? 8.0
                                : ((cal / maxScale) * 110).clamp(16.0, 115.0);

                            Color barColor;
                            if (cal == 0) {
                              barColor = AppColors.of(context).border;
                            } else if (isOverTarget) {
                              barColor = AppColors.of(context).carbsOrange;
                            } else if (isSelected) {
                              barColor = AppColors.of(context).primary;
                            } else {
                              barColor = AppColors.of(context).primary.withValues(
                                alpha: 0.65,
                              );
                            }

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedDayIndex = index;
                                });
                              },
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    width: 28,
                                    height: barHeight,
                                    decoration: BoxDecoration(
                                      color: barColor,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _shortDays[dates[index].weekday - 1],
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isSelected
                                          ? FontWeight.w800
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? AppColors.of(context).primary
                                          : AppColors.of(context).textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Kartu Rincian Catatan Hari Terpilih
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Catatan $fullDateLabel',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.of(context).textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${UserProfileModel.formatNumber(selectedTotalCal)} kcal',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.of(context).primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Divider(height: 1, color: AppColors.of(context).border),
                      const SizedBox(height: 12),
                      if (displayedMeals.isEmpty)
                        Text(
                          'Belum ada catatan makanan pada tanggal ini.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.of(context).textSecondary,
                          ),
                        )
                      else
                        ...displayedMeals.map((meal) {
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
                                        meal.name,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.of(context).textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${meal.mealCategory} • ${meal.time}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.of(context).textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${meal.calories} kcal',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.of(context).carbsOrange,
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
