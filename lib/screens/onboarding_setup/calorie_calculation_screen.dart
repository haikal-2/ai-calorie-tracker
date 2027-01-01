
import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/widgets/setup_header.dart';
import 'package:ai_calorie_tracker/widgets/health_disclaimer_card.dart';
import 'package:ai_calorie_tracker/screens/onboarding_setup/weight_goal_screen.dart';

class CalorieCalculationScreen extends StatelessWidget {
  final UserProfileModel profile;

  const CalorieCalculationScreen({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final double bmrRatio = profile.bmr / profile.tdee;
    final double activityRatio = profile.activityCalories / profile.tdee;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              const SetupHeader(
                title: 'Kalkulasi Kalori',
                stepText: 'Langkah 2/3',
              ),
              const SizedBox(height: 20),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Kartu Hasil TDEE Utama
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: AppColors.of(context).primaryLight,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.of(context).primaryBorder,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.of(context).primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.local_fire_department_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Kebutuhan Kalori Harian (TDEE)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.of(context).primary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: UserProfileModel.formatNumber(
                                      profile.tdee,
                                    ),
                                    style: TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.of(context).textPrimary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' kcal / hari',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.of(context).textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Ini adalah perkiraan total energi yang Anda bakar setiap hari termasuk aktivitas fisik.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.4,
                                color: AppColors.of(context).textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Kartu Rincian Kebutuhan Energi (BMR & Aktivitas)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.of(context).surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.of(context).border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rincian Kebutuhan Energi',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.of(context).textPrimary,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Baris BMR
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'BMR (Metabolisme Basal)',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.of(context).textPrimary,
                                  ),
                                ),
                                Text(
                                  '${UserProfileModel.formatNumber(profile.bmr)} kcal',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.of(context).primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: bmrRatio.clamp(0.1, 1.0),
                                minHeight: 7,
                                backgroundColor: AppColors.of(context).border,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.of(context).primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Energi dasar tubuh saat beristirahat total.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.of(context).textSecondary,
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Baris Faktor Aktivitas
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Faktor Aktivitas (${profile.activityLevel})',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.of(context).textPrimary,
                                  ),
                                ),
                                Text(
                                  '+${UserProfileModel.formatNumber(profile.activityCalories)} kcal',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.of(context).carbsOrange,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: activityRatio.clamp(0.1, 1.0),
                                minHeight: 7,
                                backgroundColor: AppColors.of(context).border,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.of(context).carbsOrange,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Tambahan energi dari olahraga dan aktivitas harian.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.of(context).textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Ringkasan Usia, Tinggi, Berat
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.of(context).surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.of(context).border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem(context, 'Usia', '${profile.age} thn'),
                            Container(
                              width: 1,
                              height: 28,
                              color: AppColors.of(context).border,
                            ),
                            _buildStatItem(
                              context,
                              'Tinggi',
                              '${profile.heightCm.toStringAsFixed(0)} cm',
                            ),
                            Container(
                              width: 1,
                              height: 28,
                              color: AppColors.of(context).border,
                            ),
                            _buildStatItem(
                              context,
                              'Berat',
                              '${profile.weightKg.toStringAsFixed(0)} kg',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const HealthDisclaimerCard(),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WeightGoalScreen(profile: profile),
                    ),
                  );
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Atur Target Berat Badan'),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded, size: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.of(context).textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.of(context).textPrimary,
          ),
        ),
      ],
    );
  }
}