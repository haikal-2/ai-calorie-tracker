import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';

class SpotlightTourStep {
  final GlobalKey targetKey;
  final IconData icon;
  final String title;
  final String description;
  final String actionHint;
  final VoidCallback? onTargetTap;
  final double borderRadius;
  final double padding;

  const SpotlightTourStep({
    required this.targetKey,
    required this.icon,
    required this.title,
    required this.description,
    required this.actionHint,
    this.onTargetTap,
    this.borderRadius = 18,
    this.padding = 6,
  });
}

class FeatureSpotlightTour extends StatefulWidget {
  final List<SpotlightTourStep> steps;
  final VoidCallback onComplete;
  final VoidCallback onSkip;
  final VoidCallback? onBeforeMeasure;

  const FeatureSpotlightTour({
    super.key,
    required this.steps,
    required this.onComplete,
    required this.onSkip,
    this.onBeforeMeasure,
  });

  @override
  State<FeatureSpotlightTour> createState() => _FeatureSpotlightTourState();
}

class _FeatureSpotlightTourState extends State<FeatureSpotlightTour>
    with SingleTickerProviderStateMixin {
  int _currentStepIndex = 0;
  Rect? _targetRect;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureCurrentStep());
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _measureCurrentStep() async {
    if (!mounted || widget.steps.isEmpty) return;
    widget.onBeforeMeasure?.call();

    final step = widget.steps[_currentStepIndex];
    final targetContext = step.targetKey.currentContext;
    if (targetContext != null) {
      try {
        await Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 220),
          alignment: 0.35,
          curve: Curves.easeOut,
        );
      } catch (_) {
        // Non-scrollable target (e.g., bottom nav item)
      }
    }

    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (!mounted) return;

    final ctx = step.targetKey.currentContext;
    final box = ctx?.findRenderObject() as RenderBox?;
    final overlayBox = context.findRenderObject() as RenderBox?;

    if (box != null && box.hasSize && overlayBox != null && overlayBox.hasSize) {
      final topLeft = box.localToGlobal(Offset.zero, ancestor: overlayBox);
      setState(() {
        _targetRect = (topLeft & box.size).inflate(step.padding);
      });
    } else {
      setState(() {
        _targetRect = null;
      });
    }
  }

  void _handleTargetTap() {
    final step = widget.steps[_currentStepIndex];
    step.onTargetTap?.call();

    if (_currentStepIndex + 1 >= widget.steps.length) {
      widget.onComplete();
    } else {
      setState(() {
        _currentStepIndex++;
        _targetRect = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _measureCurrentStep());
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_currentStepIndex];
    final total = widget.steps.length;
    final size = MediaQuery.sizeOf(context);
    final safePadding = MediaQuery.paddingOf(context);
    final rect = _targetRect;

    // Smart tooltip placement: below target if target is in upper half, else above
    final bool placeAbove = rect != null && rect.center.dy > size.height * 0.52;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Dimmed scrim with rounded spotlight cutout + pulsing border
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (context, _) {
              return CustomPaint(
                painter: _SpotlightScrimPainter(
                  targetRect: rect,
                  borderRadius: step.borderRadius,
                  pulseValue: _pulseAnim.value,
                ),
              );
            },
          ),

          // Block taps outside the spotlight cutout so users stay focused on the guided step
          if (rect != null) ...[
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: rect.top.clamp(0.0, size.height),
              child: const AbsorbPointer(child: SizedBox.expand()),
            ),
            Positioned(
              top: rect.bottom.clamp(0.0, size.height),
              left: 0,
              right: 0,
              bottom: 0,
              child: const AbsorbPointer(child: SizedBox.expand()),
            ),
            Positioned(
              top: rect.top.clamp(0.0, size.height),
              left: 0,
              width: rect.left.clamp(0.0, size.width),
              height: rect.height.clamp(0.0, size.height),
              child: const AbsorbPointer(child: SizedBox.expand()),
            ),
            Positioned(
              top: rect.top.clamp(0.0, size.height),
              left: rect.right.clamp(0.0, size.width),
              right: 0,
              height: rect.height.clamp(0.0, size.height),
              child: const AbsorbPointer(child: SizedBox.expand()),
            ),
            // Real interactive tap area directly over the highlighted feature
            Positioned.fromRect(
              rect: rect,
              child: Semantics(
                button: true,
                label: '${step.title}. ${step.actionHint}',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _handleTargetTap,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ] else
            const AbsorbPointer(child: SizedBox.expand()),

          // Floating instruction card
          Positioned(
            left: 20,
            right: 20,
            top: placeAbove
                ? null
                : (rect != null
                    ? (rect.bottom + 18).clamp(
                        safePadding.top + 16,
                        size.height - safePadding.bottom - 240,
                      )
                    : size.height * 0.32),
            bottom: placeAbove
                ? (size.height - rect.top + 18).clamp(
                    safePadding.bottom + 16,
                    size.height - safePadding.top - 220,
                  )
                : null,
            child: _TourTooltipCard(
              stepIndex: _currentStepIndex,
              totalSteps: total,
              step: step,
              onSkip: widget.onSkip,
              onNext: _handleTargetTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _TourTooltipCard extends StatelessWidget {
  final int stepIndex;
  final int totalSteps;
  final SpotlightTourStep step;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  const _TourTooltipCard({
    required this.stepIndex,
    required this.totalSteps,
    required this.step,
    required this.onSkip,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF182420) : AppColors.surface;
    final titleColor = isDark ? const Color(0xFFEAF2EE) : AppColors.textPrimary;
    final bodyColor =
        isDark ? const Color(0xFF9EB0A8) : AppColors.textSecondary;
    final bool isLast = stepIndex + 1 == totalSteps;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.45),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Panduan ${stepIndex + 1} / $totalSteps',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onSkip,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(48, 36),
                  foregroundColor: bodyColor,
                ),
                child: const Text(
                  'Lewati',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(step.icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      step.description,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: bodyColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.touch_app_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  step.actionHint,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: onNext,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(88, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(isLast ? 'Coba Scan' : 'Lanjut'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpotlightScrimPainter extends CustomPainter {
  final Rect? targetRect;
  final double borderRadius;
  final double pulseValue;

  _SpotlightScrimPainter({
    required this.targetRect,
    required this.borderRadius,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);

    final rect = targetRect;
    if (rect != null) {
      final rrect = RRect.fromRectAndRadius(
        rect,
        Radius.circular(borderRadius),
      );
      overlayPath.addRRect(rrect);

      // Draw dimmed overlay with clear cutout hole
      canvas.drawPath(
        overlayPath,
        Paint()..color = Colors.black.withValues(alpha: 0.64),
      );

      // Pulsing outer ring
      final pulseSpread = 3.0 + (pulseValue * 5.0);
      final pulseRRect = RRect.fromRectAndRadius(
        rect.inflate(pulseSpread),
        Radius.circular(borderRadius + pulseSpread),
      );
      canvas.drawRRect(
        pulseRRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = const Color(0xFF2CC282)
              .withValues(alpha: 0.85 - (pulseValue * 0.55)),
      );

      // Crisp inner highlight frame
      canvas.drawRRect(
        rrect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = Colors.white,
      );
    } else {
      canvas.drawPath(
        overlayPath,
        Paint()..color = Colors.black.withValues(alpha: 0.64),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpotlightScrimPainter oldDelegate) =>
      oldDelegate.targetRect != targetRect ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.pulseValue != pulseValue;
}
