import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_config.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/user_profile_model.dart';
import 'package:ai_calorie_tracker/screens/auth/login_screen.dart';
import 'package:ai_calorie_tracker/screens/onboarding_setup/weight_goal_screen.dart';
import 'package:ai_calorie_tracker/screens/profile/edit_profile_screen.dart';
import 'package:ai_calorie_tracker/services/api_client.dart';
import 'package:ai_calorie_tracker/services/auth_service.dart';
import 'package:ai_calorie_tracker/services/legal_launcher.dart';
import 'package:ai_calorie_tracker/services/notification_service.dart';
import 'package:ai_calorie_tracker/services/permission_service.dart';
import 'package:ai_calorie_tracker/widgets/health_disclaimer_card.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  Future<void> _showChangePasswordDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
  }

  Future<void> _showDeleteAccountDialog(BuildContext context) async {
    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (deleted == true && context.mounted) {
      final state = AppStateScope.of(context);
      await NotificationService.instance.cancelAllReminders();
      await AuthService.instance.signOut();
      await state.clearSession();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Akun dan seluruh data Anda telah dihapus permanen.'),
          backgroundColor: AppColors.of(context).primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Future<void> _handleReminderToggle(BuildContext context, AppState state) async {
    final willEnable = !state.reminderEnabled;

    if (willEnable) {
      final granted = await PermissionService.instance
          .ensureNotificationPermission(context);
      if (!granted || !context.mounted) return;
    }

    await state.toggleReminder();
    await NotificationService.instance.syncReminderState(state.reminderEnabled);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          state.reminderEnabled
              ? 'Pengingat makan & minum diaktifkan (07:30, 12:30, 15:00, 18:30).'
              : 'Pengingat makan & minum dinonaktifkan.',
        ),
        backgroundColor: AppColors.of(context).primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Keluar Akun',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: Text(
            'Apakah Anda yakin ingin keluar dari sesi akun ini?',
            style: TextStyle(fontSize: 14, color: AppColors.of(context).textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                final state = AppStateScope.of(context);
                await AuthService.instance.signOut();
                await state.clearSession();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.of(context).dangerRed,
                minimumSize: const Size(100, 42),
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final profile = state.profile;
    final String initialLetter =
    profile.name.isNotEmpty ? profile.name[0].toUpperCase() : 'U';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Profil Saya & Tombol Kecil Edit Profil
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Profil Saya',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.of(context).textPrimary,
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EditProfileScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.of(context).primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          size: 14,
                          color: AppColors.of(context).primary,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Edit Profil',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.of(context).primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Kartu Utama Foto, Nama, Email & Badge Aktivitas
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.of(context).surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.of(context).border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: AppColors.of(context).primaryLight,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.of(context).primary, width: 1.5),
                    ),
                    child: (profile.photoUrl != null &&
                            profile.photoUrl!.isNotEmpty)
                        ? Image.network(
                            profile.photoUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Center(
                              child: Text(
                                initialLetter,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.of(context).primary,
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              initialLetter,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.of(context).primary,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.of(context).textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          profile.email,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.of(context).textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.of(context).primaryLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            profile.activityLevel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.of(context).primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Dua Kartu Target (Target Kalori & Target Berat)
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.of(context).primaryLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.of(context).primaryBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 16,
                              color: AppColors.of(context).primary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Target Kalori',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.of(context).primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${UserProfileModel.formatNumber(state.targetCalories)} kcal',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.of(context).textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'per hari',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.of(context).textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.of(context).carbsLight.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.of(context).carbsOrange.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.flag_rounded,
                              size: 16,
                              color: AppColors.of(context).carbsOrange,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Target Berat',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.of(context).carbsOrange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${profile.targetWeightKg.toStringAsFixed(1).replaceAll('.', ',')} kg',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.of(context).textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Saat ini ${profile.weightKg.toStringAsFixed(1).replaceAll('.', ',')} kg',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.of(context).textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Kartu Informasi Pribadi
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
                    'Informasi Pribadi',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.of(context).textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _InfoRow(label: 'Usia', value: '${profile.age} tahun'),
                  Divider(height: 20, color: AppColors.of(context).border),
                  _InfoRow(label: 'Jenis Kelamin', value: profile.gender),
                  Divider(height: 20, color: AppColors.of(context).border),
                  _InfoRow(
                    label: 'Tinggi Badan',
                    value: '${profile.heightCm.toStringAsFixed(0)} cm',
                  ),
                  Divider(height: 20, color: AppColors.of(context).border),
                  _InfoRow(
                    label: 'Berat Badan Saat Ini',
                    value:
                    '${profile.weightKg.toStringAsFixed(1).replaceAll('.', ',')} kg',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Kartu Pengaturan Akun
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
                    'Pengaturan Akun',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.of(context).textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Pengingat Makan & Minum
                  InkWell(
                    onTap: () => _handleReminderToggle(context, state),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            Icons.notifications_none_rounded,
                            size: 20,
                            color: AppColors.of(context).primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Pengingat Makan & Minum',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.of(context).textPrimary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: state.reminderEnabled
                                  ? AppColors.of(context).primaryLight
                                  : AppColors.of(context).background,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              state.reminderEnabled ? 'Aktif' : 'Nonaktif',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: state.reminderEnabled
                                    ? AppColors.of(context).primary
                                    : AppColors.of(context).textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 18, color: AppColors.of(context).border),

                  // Ubah Target Berat Badan
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WeightGoalScreen(
                            profile: profile,
                            isEditMode: true,
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            Icons.track_changes_rounded,
                            size: 20,
                            color: AppColors.of(context).primary,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Ubah Target Berat Badan',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.of(context).textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: AppColors.of(context).textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 18, color: AppColors.of(context).border),

                  // Ulangi Panduan Fitur
                  InkWell(
                    onTap: () {
                      state.replayGuidedTour();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Panduan interaktif fitur dimulai.'),
                          backgroundColor: AppColors.of(context).primary,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            Icons.help_outline_rounded,
                            size: 20,
                            color: AppColors.of(context).primary,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Ulangi Panduan Fitur',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.of(context).textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: AppColors.of(context).textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 18, color: AppColors.of(context).border),

                  // Ubah Kata Sandi
                  InkWell(
                    onTap: () => _showChangePasswordDialog(context),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 20,
                            color: AppColors.of(context).primary,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Ubah Kata Sandi',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.of(context).textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: AppColors.of(context).textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 18, color: AppColors.of(context).border),

                  // Hapus Akun Permanen
                  InkWell(
                    onTap: () => _showDeleteAccountDialog(context),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_forever_outlined,
                            size: 20,
                            color: AppColors.of(context).dangerRed,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Hapus Akun Permanen',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.of(context).dangerRed,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: AppColors.of(context).dangerRed,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Kartu Kebijakan & Privasi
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
                    'Kebijakan & Privasi',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.of(context).textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => LegalLauncher.openPrivacyPolicy(context),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            Icons.privacy_tip_outlined,
                            size: 20,
                            color: AppColors.of(context).primary,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Kebijakan Privasi',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.of(context).textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.open_in_new_rounded,
                            size: 18,
                            color: AppColors.of(context).textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 18, color: AppColors.of(context).border),
                  InkWell(
                    onTap: () => LegalLauncher.openTerms(context),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            Icons.description_outlined,
                            size: 20,
                            color: AppColors.of(context).primary,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Syarat & Ketentuan',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.of(context).textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.open_in_new_rounded,
                            size: 18,
                            color: AppColors.of(context).textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 18, color: AppColors.of(context).border),
                  InkWell(
                    onTap: () => LegalLauncher.openDeleteAccountWeb(context),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            Icons.public_outlined,
                            size: 20,
                            color: AppColors.of(context).primary,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Panduan Hapus Akun (Web)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.of(context).textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.open_in_new_rounded,
                            size: 18,
                            color: AppColors.of(context).textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const HealthDisclaimerCard(),
            const SizedBox(height: 18),

            // Tombol Edit Profil
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EditProfileScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.edit_outlined, size: 19),
              label: const Text('Edit Profil'),
            ),
            const SizedBox(height: 10),

            // Tombol Keluar (Merah Lembut)
            ElevatedButton.icon(
              onPressed: () => _confirmLogout(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.of(context).dangerLight,
                foregroundColor: AppColors.of(context).dangerRed,
              ),
              icon: const Icon(Icons.logout_rounded, size: 19),
              label: const Text('Keluar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: AppColors.of(context).textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.of(context).textPrimary,
          ),
        ),
      ],
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _currentPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      await AuthService.instance.changePassword(
        currentPassword: _currentPassController.text,
        newPassword: _newPassController.text,
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kata sandi berhasil diperbarui!'),
          backgroundColor: AppColors.of(context).primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Gagal memperbarui kata sandi. Coba lagi.');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      title: const Text(
        'Ubah Kata Sandi',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_error != null) ...[
                Text(
                  _error!,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.of(context).dangerRed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              TextFormField(
                controller: _currentPassController,
                enabled: !_isSubmitting,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Kata Sandi Saat Ini',
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Kata sandi saat ini wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _newPassController,
                enabled: !_isSubmitting,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Kata Sandi Baru',
                  hintText: 'Minimal 8 karakter',
                ),
                validator: (val) {
                  if (val == null || val.length < 8) {
                    return 'Minimal 8 karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmPassController,
                enabled: !_isSubmitting,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Konfirmasi Kata Sandi Baru',
                ),
                validator: (val) {
                  if (val != _newPassController.text) {
                    return 'Kata sandi tidak cocok';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(100, 42),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  bool _confirmed = false;
  bool _isDeleting = false;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleDelete() async {
    if (!_confirmed) {
      setState(() {
        _error = 'Centang kotak konfirmasi terlebih dahulu.';
      });
      return;
    }
    if (!_formKey.currentState!.validate() || _isDeleting) return;

    if (!AppConfig.isBackendConfigured) {
      setState(() {
        _error =
            'Server produksi belum dikonfigurasi (API_BASE_URL). Gunakan halaman web Hapus Akun setelah server aktif.';
      });
      return;
    }

    setState(() {
      _isDeleting = true;
      _error = null;
    });

    try {
      await AuthService.instance.reauthenticateWithPassword(
        _passwordController.text,
      );
      await ApiClient.instance.deleteAccount();
      if (!mounted) return;
      Navigator.pop(context, true);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal menghapus akun. Periksa koneksi internet Anda.';
      });
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      title: Text(
        'Hapus Akun Permanen',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: AppColors.of(context).dangerRed,
        ),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tindakan ini tidak dapat dibatalkan. Seluruh data berikut akan dihapus permanen:\n• Akun login (Firebase Auth)\n• Profil, jurnal makanan, catatan air, riwayat berat, meal plan, & rekomendasi\n• Foto makanan dan foto profil',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: AppColors.of(context).textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              if (_error != null) ...[
                Text(
                  _error!,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.of(context).dangerRed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              TextFormField(
                controller: _passwordController,
                enabled: !_isDeleting,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Masukkan Kata Sandi Saat Ini',
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Kata sandi wajib diisi untuk konfirmasi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Checkbox(
                    value: _confirmed,
                    activeColor: AppColors.of(context).dangerRed,
                    onChanged: _isDeleting
                        ? null
                        : (v) => setState(() => _confirmed = v ?? false),
                  ),
                  Expanded(
                    child: Text(
                      'Saya memahami semua data akun akan dihapus secara permanen.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.of(context).textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _isDeleting
                      ? null
                      : () => LegalLauncher.openDeleteAccountWeb(context),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 34),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 15),
                  label: const Text(
                    'Info Hapus Akun via Web',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isDeleting ? null : () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _isDeleting ? null : _handleDelete,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFDC2626),
            foregroundColor: Colors.white,
            minimumSize: const Size(120, 42),
          ),
          child: _isDeleting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Hapus Akun'),
        ),
      ],
    );
  }
}
