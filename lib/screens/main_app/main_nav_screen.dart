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

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _selectedIndex = 0;
  bool _sessionDialogOpen = false;
  AppState? _observedState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AppStateScope.of(context).syncFromBackend();
      }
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
    if ((_observedState?.sessionExpired ?? false) && !_sessionDialogOpen) {
      _showSessionExpiredDialog();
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
          content: const Text(
            'Sesi login Anda telah kedaluwarsa. Silakan masuk kembali untuk menjaga keamanan akun.',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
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

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      DashboardScreen(
        onOpenJournal: () => _changeTab(1),
        onOpenScan: _openAiScan,
        onOpenProgress: () => _changeTab(2),
      ),
      const FoodJournalScreen(),
      const ProgressTrackingScreen(),
      const UserProfileScreen(),
    ];

    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selectedIndex != 0) {
          _changeTab(0);
        }
      },
      child: Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 68,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  isSelected: _selectedIndex == 0,
                  onTap: () => _changeTab(0),
                ),
                _NavItem(
                  icon: Icons.menu_book_rounded,
                  label: 'Journal',
                  isSelected: _selectedIndex == 1,
                  onTap: () => _changeTab(1),
                ),
                Semantics(
                  button: true,
                  label: 'Scan Foto Makanan AI',
                  child: Tooltip(
                    message: 'Scan Foto Makanan AI',
                    child: InkWell(
                      onTap: _openAiScan,
                      borderRadius: BorderRadius.circular(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 52,
                          minHeight: 48,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt_outlined,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Scan',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _NavItem(
                  icon: Icons.trending_up_rounded,
                  label: 'Progress',
                  isSelected: _selectedIndex == 2,
                  onTap: () => _changeTab(2),
                ),
                _NavItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Profile',
                  isSelected: _selectedIndex == 3,
                  onTap: () => _changeTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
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
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color color =
    isSelected ? AppColors.primary : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 52, minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: 3),
                Text(
                  label,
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