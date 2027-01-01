
import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';

class AuthHeader extends StatelessWidget {
  final bool showBackButton;

  const AuthHeader({super.key, this.showBackButton = true});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SizedBox(
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showBackButton && Navigator.canPop(context))
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: 'Kembali',
                onPressed: () => Navigator.pop(context),
                icon: Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: c.textPrimary,
                ),
                style: IconButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  backgroundColor: c.surface,
                  side: BorderSide(color: c.border),
                ),
              ),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.eco_rounded, color: c.primary, size: 22),
              const SizedBox(width: 8),
              Text(
                'AI Calorie Tracker',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}