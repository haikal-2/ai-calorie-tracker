import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/food_item_model.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/screens/tracking/food_recommendation_screen.dart';
import 'package:ai_calorie_tracker/services/api_client.dart';
import 'package:ai_calorie_tracker/widgets/health_disclaimer_card.dart';

class MealPlannerScreen extends StatefulWidget {
  const MealPlannerScreen({super.key});

  @override
  State<MealPlannerScreen> createState() => _MealPlannerScreenState();
}

class _MealPlannerScreenState extends State<MealPlannerScreen> {
  bool _isGenerating = false;
  String? _error;

  Future<void> _generateTodayMealPlan() async {
    if (_isGenerating) return;
    final state = AppStateScope.of(context);
    setState(() {
      _isGenerating = true;
      _error = null;
    });

    try {
      final raw = await ApiClient.instance.generateMealPlan(state.todayIsoDate);
      final plan = MealPlanEntry.fromJson(raw);
      final updated = [
        plan,
        ...state.mealPlans.where((p) => p.date != plan.date),
      ];
      await state.setMealPlans(updated);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal membuat rencana menu AI. Periksa koneksi Anda.';
      });
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  Future<void> _logPlannedMeal(PlannedMealItem meal) async {
    final now = DateTime.now();
    await AppStateScope.of(context).addFood(
      FoodItemModel(
        id: 'plan_${now.millisecondsSinceEpoch}',
        name: meal.foodName,
        portion: meal.portion,
        calories: meal.calories,
        protein: meal.protein,
        carbs: meal.carbs,
        fat: meal.fat,
        mealCategory: meal.mealType,
        time:
            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB',
        localDate: AppState.formatIsoDate(now),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${meal.foodName} dicatat ke ${meal.mealType}!'),
        backgroundColor: AppColors.of(context).primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  IconData _iconForMealType(String mealType) {
    switch (mealType) {
      case 'Sarapan':
        return Icons.egg_alt_outlined;
      case 'Makan Siang':
        return Icons.kebab_dining_outlined;
      case 'Makan Malam':
        return Icons.dinner_dining_outlined;
      default:
        return Icons.spa_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final String targetFormatted = UserProfileModel.formatNumber(
      state.targetCalories,
    );

    final MealPlanEntry? activePlan = state.mealPlans.isNotEmpty
        ? state.mealPlans.firstWhere(
            (p) => p.date == state.todayIsoDate,
            orElse: () => state.mealPlans.first,
          )
        : null;

    final int totalPlanCalories = activePlan?.totalCalories ?? 0;
    final int diff = (totalPlanCalories - state.targetCalories).abs();
    final bool isOnTarget =
        activePlan != null && diff <= (state.targetCalories * 0.12).round();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Meal Planner AI',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.of(context).textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Target harian $targetFormatted kcal',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.of(context).primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: _isGenerating ? null : _generateTodayMealPlan,
                icon: _isGenerating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.auto_awesome_rounded, size: 19),
                label: Text(
                  _isGenerating
                      ? 'Menyusun Rencana Menu AI...'
                      : 'Buat Rencana Menu Hari Ini (AI)',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.of(context).dangerLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.of(context).dangerRed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (activePlan == null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.of(context).surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.of(context).border),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 38,
                        color: AppColors.of(context).textSecondary,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Belum ada rencana menu harian',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.of(context).textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Tekan tombol di atas agar AI menyusun menu Sarapan hingga Camilan sesuai target kalori Anda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.of(context).textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.of(context).primaryLight,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.of(context).primaryBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Rencana (${AppState.formatShortIndonesianDate(activePlan.date)})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.of(context).primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${UserProfileModel.formatNumber(totalPlanCalories)} kcal',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.of(context).textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isOnTarget
                              ? AppColors.of(context).primaryButton
                              : const Color(0xFFB45309),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isOnTarget ? 'Sesuai Target' : 'Perlu Penyesuaian',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ...activePlan.meals.map((meal) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.of(context).surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.of(context).border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.of(context).primaryLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _iconForMealType(meal.mealType),
                              color: AppColors.of(context).primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  meal.mealType,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.of(context).primary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  meal.foodName,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.of(context).textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${meal.portion} • P ${meal.protein}g • K ${meal.carbs}g • L ${meal.fat}g',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.of(context).textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${meal.calories} kcal',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.of(context).carbsOrange,
                                ),
                              ),
                              TextButton(
                                onPressed: () => _logPlannedMeal(meal),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  minimumSize: const Size(48, 32),
                                ),
                                child: const Text('+ Catat'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FoodRecommendationScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: const Text('Lihat Rekomendasi Menu AI'),
              ),
              const SizedBox(height: 16),
              const HealthDisclaimerCard(),
            ],
          ),
        ),
      ),
    );
  }
}
