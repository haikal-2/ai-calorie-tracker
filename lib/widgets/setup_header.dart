
import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';

class SetupHeader extends StatelessWidget {
  final String title;
  final String stepText;

  const SetupHeader({
    super.key,
    required this.title,
    required this.stepText,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Row(
      children: [
        if (Navigator.canPop(context)) ...[
          IconButton(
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
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: c.textPrimary,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: c.primaryLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            stepText,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: c.primary,
            ),
          ),
        ),
      ],
    );
  }
}