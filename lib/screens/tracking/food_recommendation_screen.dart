import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/food_item_model.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/services/api_client.dart';
import 'package:ai_calorie_tracker/widgets/health_disclaimer_card.dart';

class FoodRecommendationScreen extends StatefulWidget {
  const FoodRecommendationScreen({super.key});

  @override
  State<FoodRecommendationScreen> createState() =>
      _FoodRecommendationScreenState();
}

class _FoodRecommendationScreenState extends State<FoodRecommendationScreen> {
  String _selectedFilter = 'Semua';
  bool _isGenerating = false;
  String? _error;

  final List<String> _filters = const [
    'Semua',
    'Tinggi Protein',
    'Rendah Kalori',
  ];

  Future<void> _generateRecommendations() async {
    if (_isGenerating) return;
    final state = AppStateScope.of(context);
    setState(() {
      _isGenerating = true;
      _error = null;
    });

    try {
      final raw = await ApiClient.instance.generateRecommendations(
        remainingCalories: state.remainingCalories,
      );
      final items = raw.map(FoodRecommendationItem.fromJson).toList();
      await state.setRecommendations(items);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal membuat rekomendasi makanan AI. Periksa koneksi Anda.';
      });
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  Future<void> _addDishToJournal(FoodRecommendationItem dish) async {
    final now = DateTime.now();
    final hour = now.hour;
    final mealCategory = hour < 10
        ? 'Sarapan'
        : hour < 15
        ? 'Makan Siang'
        : hour < 21
        ? 'Makan Malam'
        : 'Camilan';

    final item = FoodItemModel(
      id: 'rec_${now.millisecondsSinceEpoch}',
      name: dish.foodName,
      portion: '1 porsi',
      calories: dish.calories,
      protein: dish.protein,
      carbs: dish.carbs,
      fat: dish.fat,
      mealCategory: mealCategory,
      time:
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB',
      localDate: AppState.formatIsoDate(now),
    );

    await AppStateScope.of(context).addFood(item);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${dish.foodName} ditambahkan ke $mealCategory!'),
        backgroundColor: AppColors.of(context).primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final String remainingText = UserProfileModel.formatNumber(
      state.remainingCalories,
    );

    final List<FoodRecommendationItem> filteredDishes =
        state.recommendations.where((d) {
          if (_selectedFilter == 'Tinggi Protein') return d.protein >= 20;
          if (_selectedFilter == 'Rendah Kalori') return d.calories <= 400;
          return true;
        }).toList();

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
                          'Rekomendasi Makanan AI',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.of(context).textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Sesuai target ${state.profile.goal.toLowerCase()} (Sisa $remainingText kcal)',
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
                onPressed: _isGenerating ? null : _generateRecommendations,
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
                      ? 'Menyusun Rekomendasi AI...'
                      : 'Buat Rekomendasi Sesuai Sisa Kalori',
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
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.map((filter) {
                    final bool isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(filter),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() => _selectedFilter = filter);
                        },
                        selectedColor: AppColors.of(context).primaryButton,
                        backgroundColor: AppColors.of(context).surface,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white
                              : AppColors.of(context).textSecondary,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.of(context).primary
                                : AppColors.of(context).border,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              if (filteredDishes.isEmpty)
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
                        Icons.restaurant_menu_rounded,
                        size: 40,
                        color: AppColors.of(context).textSecondary,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Belum ada rekomendasi makanan',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.of(context).textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Tekan tombol di atas untuk membuat rekomendasi makanan personal dari AI sesuai sisa kalori harian Anda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.of(context).textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...filteredDishes.map((dish) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Container(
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
                                  dish.foodName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.of(context).textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.of(context).carbsLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${dish.calories} kcal',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.of(context).carbsOrange,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            dish.description,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.of(context).textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Protein ${dish.protein} g • Karbo ${dish.carbs} g • Lemak ${dish.fat} g',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.of(context).primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dish.reason,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: AppColors.of(context).textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () => _addDishToJournal(dish),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 44),
                            ),
                            child: const Text('Tambah ke Food Journal'),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 8),
              const HealthDisclaimerCard(),
            ],
          ),
        ),
      ),
    );
  }
}
