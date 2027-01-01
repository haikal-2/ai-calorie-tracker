import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/screens/auth/login_screen.dart';
import 'package:ai_calorie_tracker/screens/main_app/dashboard_screen.dart';
import 'package:ai_calorie_tracker/screens/main_app/food_journal_screen.dart';
import 'package:ai_calorie_tracker/screens/main_app/ai_scan_screen.dart';
import 'package:ai_calorie_tracker/screens/tracking/progress_tracking_screen.dart';
import 'package:ai_calorie_tracker/screens/profile/user_profile_screen.dart';
import 'package:ai_calorie_tracker/services/auth_service.dart';
import 'package:ai_calorie_tracker/widgets/feature_spotlight_tour.dart';

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _selectedIndex = 0;
  bool _sessionDialogOpen = false;
  int _lastTourTriggerId = -1;
  AppState? _observedState;

  final GlobalKey _calorieCardKey = GlobalKey();
  final GlobalKey _waterAddKey = GlobalKey();
  final GlobalKey _journalNavKey = GlobalKey();
  final GlobalKey _progressNavKey = GlobalKey();
  final GlobalKey _scanNavKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final state = AppStateScope.of(context);
      await state.syncFromBackend();
      if (!mounted) return;
      await state.evaluateGuidedTourEligibility();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentState = AppStateScope.of(context);
    if (_observedState != currentState) {
      _observedState?.removeListener(_onAppStateChanged);
      _observedState = currentState;
      _observedState?.addListener(_onAppStateChanged);
    }
    if (currentState.sessionExpired && !_sessionDialogOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showSessionExpiredDialog();
      });
    }
  }

  @override
  void dispose() {
    _observedState?.removeListener(_onAppStateChanged);
    super.dispose();
  }

  void _onAppStateChanged() {
    if (!mounted) return;
    final state = _observedState;
    if (state == null) return;
    if (state.sessionExpired && !_sessionDialogOpen) {
      _showSessionExpiredDialog();
    }
    if (state.showGuidedTour && state.tourTriggerId != _lastTourTriggerId) {
      _lastTourTriggerId = state.tourTriggerId;
      if (_selectedIndex != 0) {
        setState(() => _selectedIndex = 0);
      }
    }
  }

  Future<void> _showSessionExpiredDialog() async {
    if (_sessionDialogOpen || !mounted) return;
    _sessionDialogOpen = true;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Sesi Berakhir',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: Text(
            'Sesi login Anda telah kedaluwarsa. Silakan masuk kembali untuk menjaga keamanan akun.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.of(dialogContext).textSecondary,
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                final state = AppStateScope.of(context);
                await AuthService.instance.signOut();
                await state.clearSession();
                if (!mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              child: const Text('Masuk Kembali'),
            ),
          ],
        );
      },
    );
    _sessionDialogOpen = false;
  }

  void _changeTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openAiScan() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AiScanScreen()),
    );
  }

  List<SpotlightTourStep> _buildTourSteps(AppState state) {
    return [
      SpotlightTourStep(
        targetKey: _calorieCardKey,
        icon: Icons.local_fire_department_rounded,
        title: 'Pantau Sisa Kalori & Makro',
        description:
            'Di sini kamu melihat sisa kalori harian serta progres Protein, Karbohidrat, dan Lemak sesuai targetmu.',
        actionHint: 'Ketuk kartu kalori untuk lanjut',
        borderRadius: 20,
        padding: 4,
      ),
      SpotlightTourStep(
        targetKey: _waterAddKey,
        icon: Icons.water_drop_rounded,
        title: 'Catat Air Minum Cepat',
        description:
            'Tekan tombol +250 ml ini setiap kali kamu minum satu gelas air putih agar hidrasi harianmu terpantau.',
        actionHint: 'Ketuk +250 ml untuk langsung mencatat',
        borderRadius: 12,
        padding: 6,
        onTargetTap: () {
          state.addWater(250);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                '+250 ml air putih berhasil dicatat!',
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: AppColors.of(context).waterButton,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
      SpotlightTourStep(
        targetKey: _journalNavKey,
        icon: Icons.menu_book_rounded,
        title: 'Buka Food Journal',
        description:
            'Catat makanan manual, pilih tanggal, serta edit atau hapus catatan berdasarkan waktu makan di tab Journal.',
        actionHint: 'Ketuk tab Journal untuk membukanya',
        borderRadius: 14,
        padding: 4,
        onTargetTap: () => _changeTab(1),
      ),
      SpotlightTourStep(
        targetKey: _progressNavKey,
        icon: Icons.trending_up_rounded,
        title: 'Pantau Progres Berat Badan',
        description:
            'Lihat grafik perkembangan berat badanmu, persentase target tercapai, dan perbarui berat badan di tab Progress.',
        actionHint: 'Ketuk tab Progress untuk membukanya',
        borderRadius: 14,
        padding: 4,
        onTargetTap: () => _changeTab(2),
      ),
      SpotlightTourStep(
        targetKey: _scanNavKey,
        icon: Icons.camera_alt_rounded,
        title: 'Scan Foto Makanan dengan AI',
        description:
            'Fitur utama! Foto makananmu atau pilih dari galeri untuk menghitung estimasi kalori dan nutrisi otomatis.',
        actionHint: 'Ketuk tombol Scan untuk mencoba',
        borderRadius: 28,
        padding: 6,
        onTargetTap: () {
          _changeTab(0);
          _openAiScan();
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final state = AppStateScope.of(context);
    final List<Widget> pages = [
      DashboardScreen(
        onOpenJournal: () => _changeTab(1),
        onOpenScan: _openAiScan,
        onOpenProgress: () => _changeTab(2),
        calorieCardKey: _calorieCardKey,
        waterAddKey: _waterAddKey,
      ),
      const FoodJournalScreen(),
      const ProgressTrackingScreen(),
      const UserProfileScreen(),
    ];

    return PopScope(
      canPop: _selectedIndex == 0 && !state.showGuidedTour,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (state.showGuidedTour) {
          state.completeGuidedTour();
        } else if (_selectedIndex != 0) {
          _changeTab(0);
        }
      },
      child: Stack(
        children: [
          Scaffold(
            body: IndexedStack(
              index: _selectedIndex,
              children: pages,
            ),
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                color: c.surface,
                border: Border(
                  top: BorderSide(color: c.border),
                ),
              ),
              child: SafeArea(
                child: SizedBox(
                  height: 70,
                  child: Row(
                    children: [
                      Expanded(
                        child: _NavItem(
                          icon: Icons.home_rounded,
                          label: 'Home',
                          isSelected: _selectedIndex == 0,
                          onTap: () => _changeTab(0),
                        ),
                      ),
                      Expanded(
                        child: _NavItem(
                          key: _journalNavKey,
                          icon: Icons.menu_book_rounded,
                          label: 'Journal',
                          isSelected: _selectedIndex == 1,
                          onTap: () => _changeTab(1),
                        ),
                      ),
                      Expanded(
                        child: Semantics(
                          button: true,
                          label: 'Scan Foto Makanan AI',
                          child: Tooltip(
                            message: 'Scan Foto Makanan AI',
                            child: InkWell(
                              key: _scanNavKey,
                              onTap: _openAiScan,
                              borderRadius: BorderRadius.circular(24),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: c.primaryButton,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt_outlined,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        'Scan',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: c.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _NavItem(
                          key: _progressNavKey,
                          icon: Icons.trending_up_rounded,
                          label: 'Progress',
                          isSelected: _selectedIndex == 2,
                          onTap: () => _changeTab(2),
                        ),
                      ),
                      Expanded(
                        child: _NavItem(
                          icon: Icons.person_outline_rounded,
                          label: 'Profile',
                          isSelected: _selectedIndex == 3,
                          onTap: () => _changeTab(3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (state.showGuidedTour)
            FeatureSpotlightTour(
              key: ValueKey('tour_${state.tourTriggerId}'),
              steps: _buildTourSteps(state),
              onComplete: () => state.completeGuidedTour(),
              onSkip: () => state.completeGuidedTour(),
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final Color color = isSelected ? c.primary : c.textSecondary;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: color,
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
