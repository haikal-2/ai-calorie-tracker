import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/core/input_validators.dart';
import 'package:ai_calorie_tracker/widgets/sync_status_banner.dart';

class ProgressTrackingScreen extends StatelessWidget {
  const ProgressTrackingScreen({super.key});

  static double calculateProgressRatio({
    required double initialKg,
    required double currentKg,
    required double targetKg,
  }) {
    final double targetDelta = targetKg - initialKg;
    if (targetDelta.abs() < 0.05) {
      return (currentKg - targetKg).abs() <= 0.5 ? 1.0 : 0.0;
    }
    final double currentDelta = currentKg - initialKg;
    return (currentDelta / targetDelta).clamp(0.0, 1.0);
  }

  static String _formatSignedKg(double value) {
    final formatted = value.abs().toStringAsFixed(1).replaceAll('.', ',');
    if (value > 0.04) return '+$formatted';
    if (value < -0.04) return '-$formatted';
    return '0,0';
  }

  Future<void> _showUpdateWeightDialog(
    BuildContext context,
    AppState state,
  ) async {
    final newWeight = await showDialog<double>(
      context: context,
      builder: (_) => _UpdateWeightDialog(initialWeight: state.profile.weightKg),
    );
    if (newWeight != null) {
      await state.updateCurrentWeight(newWeight);
    }
  }

  Future<void> _confirmDeleteWeight(
    BuildContext context,
    AppState state,
    WeightLogEntry log,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Hapus Catatan Berat',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Hapus catatan ${log.weightKg.toStringAsFixed(1).replaceAll('.', ',')} kg (${log.date})?',
          style: TextStyle(fontSize: 14, color: AppColors.of(context).textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.of(context).dangerRed,
              minimumSize: const Size(100, 42),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await state.deleteWeightLog(log.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Catatan berat badan dihapus.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final double initialW = state.initialWeightKg;
    final double currentW = state.profile.weightKg;
    final double targetW = state.profile.targetWeightKg;

    final double targetDelta = targetW - initialW;
    final double currentDelta = currentW - initialW;
    final double progressRatio = calculateProgressRatio(
      initialKg: initialW,
      currentKg: currentW,
      targetKg: targetW,
    );
    final int percentAchieved = (progressRatio * 100).round();
    final double remainingKg = (currentW - targetW).abs();

    final List<double> chartWeights = state.weightLogs
        .take(4)
        .map((e) => e.weightKg)
        .toList()
        .reversed
        .toList();

    final bool canPop = Navigator.canPop(context);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => state.syncFromBackend(),
          color: AppColors.of(context).primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        if (canPop) ...[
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
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Progress Tracking',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.of(context).textPrimary,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Perkembangan Berat Badan',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.of(context).textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.of(context).primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$percentAchieved% Tercapai',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.of(context).primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const SyncStatusBanner(),

            // 3 Kartu Stat Berat (Berat Awal, Saat Ini, Target)
            Row(
              children: [
                Expanded(
                  child: _WeightStatBox(
                    label: 'Berat Awal',
                    value: '${initialW.toStringAsFixed(1).replaceAll('.', ',')} kg',
                    isHighlighted: false,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _WeightStatBox(
                    label: 'Saat Ini',
                    value: '${currentW.toStringAsFixed(1).replaceAll('.', ',')} kg',
                    isHighlighted: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _WeightStatBox(
                    label: 'Target',
                    value: '${targetW.toStringAsFixed(1).replaceAll('.', ',')} kg',
                    isHighlighted: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Kartu Progres Menuju Target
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Progres Menuju Target',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.of(context).textPrimary,
                        ),
                      ),
                      Text(
                        '${_formatSignedKg(currentDelta)} / ${_formatSignedKg(targetDelta)} kg',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.of(context).primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progressRatio,
                      minHeight: 8,
                      backgroundColor: AppColors.of(context).border,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.of(context).primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tersisa ${remainingKg.toStringAsFixed(1).replaceAll('.', ',')} kg lagi menuju target ideal.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.of(context).textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Kartu Grafik Berat Badan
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Grafik Berat Badan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.of(context).textPrimary,
                        ),
                      ),
                      Text(
                        '4 Minggu Terakhir',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.of(context).textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (chartWeights.isEmpty)
                    SizedBox(
                      height: 80,
                      child: Center(
                        child: Text(
                          'Belum ada data grafik berat badan. Tekan "+ Perbarui Berat" untuk mulai mencatat.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.of(context).textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: 110,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _WeightLineChartPainter(
                          weights: chartWeights,
                          lineColor: AppColors.of(context).primary,
                          labelColor: AppColors.of(context).textPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Kartu Riwayat Pembaruan + Tombol Perbarui Berat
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Riwayat Pembaruan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.of(context).textPrimary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _showUpdateWeightDialog(context, state),
                        child: Text(
                          '+ Perbarui Berat',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.of(context).primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(height: 1, color: AppColors.of(context).border),
                  const SizedBox(height: 12),
                  if (state.weightLogs.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Belum ada riwayat pembaruan berat badan.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.of(context).textSecondary,
                        ),
                      ),
                    )
                  else
                    ...state.weightLogs.map((log) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    log.date,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.of(context).textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    log.note,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.of(context).textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${log.weightKg.toStringAsFixed(1).replaceAll('.', ',')} kg',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.of(context).primary,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Hapus catatan berat',
                              onPressed: () =>
                                  _confirmDeleteWeight(context, state, log),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: AppColors.of(context).dangerRed,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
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

class _WeightStatBox extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlighted;

  const _WeightStatBox({
    required this.label,
    required this.value,
    required this.isHighlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: isHighlighted ? AppColors.of(context).primaryLight : AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isHighlighted ? AppColors.of(context).primaryBorder : AppColors.of(context).border,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isHighlighted ? AppColors.of(context).primary : AppColors.of(context).textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: isHighlighted ? AppColors.of(context).primary : AppColors.of(context).textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightLineChartPainter extends CustomPainter {
  final List<double> weights;
  final Color lineColor;
  final Color labelColor;

  _WeightLineChartPainter({
    required this.weights,
    required this.lineColor,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (weights.isEmpty) return;

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    final double minW = weights.reduce((a, b) => a < b ? a : b) - 1.0;
    final double maxW = weights.reduce((a, b) => a > b ? a : b) + 1.0;
    final double range = (maxW - minW) == 0 ? 1.0 : (maxW - minW);

    final List<Offset> points = [];
    final double horizontalPadding = 24.0;
    final double usableWidth = size.width - (horizontalPadding * 2);

    for (int i = 0; i < weights.length; i++) {
      final double dx = weights.length == 1
          ? size.width / 2
          : horizontalPadding + (usableWidth * i / (weights.length - 1));
      final double normalized = (weights[i] - minW) / range;
      final double dy = size.height - 20 - (normalized * (size.height - 46));
      points.add(Offset(dx, dy));
    }

    if (points.length > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, linePaint);
    }

    for (int i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 5, dotPaint);
      final textPainter = TextPainter(
        text: TextSpan(
          text: weights[i].toStringAsFixed(1).replaceAll('.', ','),
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: labelColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(points[i].dx - (textPainter.width / 2), points[i].dy - 20),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeightLineChartPainter oldDelegate) =>
      !listEquals(oldDelegate.weights, weights) ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.labelColor != labelColor;
}

class _UpdateWeightDialog extends StatefulWidget {
  final double initialWeight;

  const _UpdateWeightDialog({required this.initialWeight});

  @override
  State<_UpdateWeightDialog> createState() => _UpdateWeightDialogState();
}

class _UpdateWeightDialogState extends State<_UpdateWeightDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialWeight.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final val = InputValidators.parseDecimal(_controller.text)!;
      Navigator.pop(context, val);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text(
        'Perbarui Berat Badan',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Berat Badan Saat Ini (kg)',
            hintText: 'Contoh: 61,5',
          ),
          validator: InputValidators.validateWeightKg,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(minimumSize: const Size(100, 42)),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
