import 'package:ai_calorie_tracker/screens/auth/login_screen.dart';
import 'package:ai_calorie_tracker/screens/auth/register_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingData> _slides = const [
    _OnboardingData(
      badge: '1 dari 3 • Pengenalan AI',
      title: 'Foto Makanan, Langsung\nTahu Kalorinya',
      desc:
      'Arahkan kamera ke hidangan Indonesia favoritmu. Teknologi AI akan menghitung estimasi kalori, protein, karbohidrat, dan lemak secara otomatis.',
      icon: Icons.camera_alt_rounded,
    ),
    _OnboardingData(
      badge: '2 dari 3 • Target Personal',
      title: 'Kebutuhan Kalori Sesuai\nProfil & Targetmu',
      desc:
      'Hitung BMR dan TDEE harian secara akurat berdasarkan usia, tinggi, berat badan, serta aktivitas fisik untuk menurunkan atau menaikkan berat badan.',
      icon: Icons.track_changes_rounded,
    ),
    _OnboardingData(
      badge: '3 dari 3 • Pantau Harian',
      title: 'Catat Jurnal Makan &\nProgres Berat Badan',
      desc:
      'Pantau sisa kalori harian, konsumsi air putih, dan grafik perkembangan berat badanmu dalam satu aplikasi yang praktis.',
      icon: Icons.insights_rounded,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextSlide() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RegisterScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // Header Atas: Logo & Tombol Lewati
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.eco_rounded, color: AppColors.of(context).primary, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'AI Calorie Tracker',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.of(context).textPrimary,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    child: Text(
                      'Lewati',
                      style: TextStyle(
                        color: AppColors.of(context).primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              // Konten Slide yang Bisa Digeser
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Bingkai Ilustrasi
                        Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            color: AppColors.of(context).primaryLight,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: AppColors.of(context).primaryBorder,
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                color: AppColors.of(context).surface,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.of(context).primary.withValues(alpha: 0.12),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Icon(
                                slide.icon,
                                size: 46,
                                color: AppColors.of(context).primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Badge Langkah Slide
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.of(context).primaryLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            slide.badge,
                            style: TextStyle(
                              color: AppColors.of(context).primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Judul Slide
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                            color: AppColors.of(context).textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Deskripsi Slide
                        Text(
                          slide.desc,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: AppColors.of(context).textSecondary,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Indikator Titik (Dots)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final bool isActive = _currentPage == index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 7,
                    width: isActive ? 24 : 7,
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.of(context).primary : AppColors.of(context).border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),

              // Tombol Utama (Lanjut)
              ElevatedButton(
                onPressed: _nextSlide,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _currentPage == _slides.length - 1
                          ? 'Daftar Sekarang'
                          : 'Lanjut',
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 20),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Tombol Sekunder (Sudah Punya Akun? Masuk)
              OutlinedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                child: const Text('Sudah Punya Akun? Masuk'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingData {
  final String badge;
  final String title;
  final String desc;
  final IconData icon;

  const _OnboardingData({
    required this.badge,
    required this.title,
    required this.desc,
    required this.icon,
  });
}