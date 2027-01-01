import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_state.dart';
import 'package:ai_calorie_tracker/models/food_item_model.dart';
import 'package:ai_calorie_tracker/services/api_client.dart';
import 'package:ai_calorie_tracker/widgets/health_disclaimer_card.dart';

class CalorieEstimationScreen extends StatefulWidget {
  final String? resultId;
  final String? imageUrl;
  final Uint8List? previewBytes;
  final String foodName;
  final String basePortionLabel;
  final double baseServingSize;
  final int baseCalories;
  final int baseProtein;
  final int baseCarbs;
  final int baseFat;

  const CalorieEstimationScreen({
    super.key,
    this.resultId,
    this.imageUrl,
    this.previewBytes,
    required this.foodName,
    required this.basePortionLabel,
    this.baseServingSize = 150,
    required this.baseCalories,
    required this.baseProtein,
    required this.baseCarbs,
    required this.baseFat,
  });

  @override
  State<CalorieEstimationScreen> createState() =>
      _CalorieEstimationScreenState();
}

class _CalorieEstimationScreenState extends State<CalorieEstimationScreen> {
  double _portionMultiplier = 1.0;
  String _selectedCategory = 'Makan Siang';
  late String _foodName;
  bool _isSaving = false;

  final List<String> _categories = const [
    'Sarapan',
    'Makan Siang',
    'Makan Malam',
    'Camilan',
  ];

  @override
  void initState() {
    super.initState();
    _foodName = widget.foodName;
    final hour = DateTime.now().hour;
    if (hour < 10) {
      _selectedCategory = 'Sarapan';
    } else if (hour < 15) {
      _selectedCategory = 'Makan Siang';
    } else if (hour < 21) {
      _selectedCategory = 'Makan Malam';
    } else {
      _selectedCategory = 'Camilan';
    }
  }

  void _updatePortion(double delta) {
    setState(() {
      final next = _portionMultiplier + delta;
      if (next >= 0.5 && next <= 5.0) {
        _portionMultiplier = next;
      }
    });
  }

  Future<void> _showCorrectionDialog() async {
    final corrected = await showDialog<String>(
      context: context,
      builder: (_) => _TextInputDialog(
        title: 'Koreksi Nama Makanan',
        label: 'Nama Makanan yang Benar',
        initialValue: _foodName,
        submitLabel: 'Simpan Koreksi',
      ),
    );

    if (corrected == null || corrected.trim().isEmpty || !mounted) return;
    final cleanName = corrected.trim();
    setState(() => _foodName = cleanName);

    if (widget.resultId != null && widget.resultId!.isNotEmpty) {
      try {
        await ApiClient.instance.updateAiResult(widget.resultId!, {
          'correctedFood': cleanName,
          'finalFood': cleanName,
        });
      } catch (_) {
        // Disimpan lokal pada item jurnal meski koreksi server gagal.
      }
    }
  }

  Future<void> _showReportDialog() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _TextInputDialog(
        title: 'Laporkan Hasil AI',
        label: 'Jelaskan masalah (mis. salah kenali makanan / konten tidak pantas)',
        initialValue: '',
        submitLabel: 'Kirim Laporan',
      ),
    );

    if (reason == null || reason.trim().isEmpty || !mounted) return;

    if (widget.resultId != null && widget.resultId!.isNotEmpty) {
      try {
        await ApiClient.instance.reportAiResult(widget.resultId!, reason.trim());
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terima kasih! Laporan hasil AI telah dikirim.'),
            backgroundColor: AppColors.of(context).primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } on ApiException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: AppColors.of(context).dangerRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Masukan laporan hasil AI telah dicatat.'),
          backgroundColor: AppColors.of(context).primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _saveToJournal() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final int totalCalories = (widget.baseCalories * _portionMultiplier).round();
    final int totalProtein = (widget.baseProtein * _portionMultiplier).round();
    final int totalCarbs = (widget.baseCarbs * _portionMultiplier).round();
    final int totalFat = (widget.baseFat * _portionMultiplier).round();
    final double serving = widget.baseServingSize * _portionMultiplier;

    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB';

    final item = FoodItemModel(
      id: 'ai_${now.millisecondsSinceEpoch}',
      name: _foodName,
      portion:
          '${_portionMultiplier.toStringAsFixed(1)}x ${widget.basePortionLabel}',
      servingSize: serving,
      calories: totalCalories,
      protein: totalProtein,
      carbs: totalCarbs,
      fat: totalFat,
      mealCategory: _selectedCategory,
      time: timeStr,
      localDate: AppState.formatIsoDate(now),
      isAiDetected: true,
    );

    await AppStateScope.of(context).addFood(item);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$_foodName ($totalCalories kcal) disimpan ke $_selectedCategory!',
        ),
        backgroundColor: AppColors.of(context).primary,
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final int estCalories = (widget.baseCalories * _portionMultiplier).round();
    final int estProtein = (widget.baseProtein * _portionMultiplier).round();
    final int estCarbs = (widget.baseCarbs * _portionMultiplier).round();
    final int estFat = (widget.baseFat * _portionMultiplier).round();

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
                    child: Text(
                      'Estimasi Kalori AI',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.of(context).textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Laporkan hasil AI',
                    onPressed: _showReportDialog,
                    icon: Icon(
                      Icons.flag_outlined,
                      color: AppColors.of(context).textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                height: 170,
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.of(context).primaryLight,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.of(context).primaryBorder),
                ),
                child: widget.previewBytes != null
                    ? Image.memory(widget.previewBytes!, fit: BoxFit.cover)
                    : (widget.imageUrl != null && widget.imageUrl!.isNotEmpty)
                    ? Image.network(widget.imageUrl!, fit: BoxFit.cover)
                    : Center(
                        child: Icon(
                          Icons.dinner_dining_rounded,
                          size: 42,
                          color: AppColors.of(context).primary,
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      _foodName,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.of(context).textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: _showCorrectionDialog,
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Koreksi'),
                  ),
                ],
              ),
              Text(
                'Estimasi ukuran porsi: ${widget.basePortionLabel}',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.of(context).textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.of(context).surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.of(context).border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sesuaikan Jumlah Porsi',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.of(context).textPrimary,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Koreksi jika porsi lebih kecil/besar',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.of(context).textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Kurangi porsi',
                      onPressed: () => _updatePortion(-0.5),
                      icon: const Icon(Icons.remove_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.of(context).background,
                        side: BorderSide(color: AppColors.of(context).border),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        _portionMultiplier.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.of(context).textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tambah porsi',
                      onPressed: () => _updatePortion(0.5),
                      icon: Icon(
                        Icons.add_rounded,
                        color: AppColors.of(context).primary,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.of(context).primaryLight,
                        side: BorderSide(color: AppColors.of(context).primaryBorder),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.of(context).primaryLight,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.of(context).primaryBorder),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Estimasi Total Kalori',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.of(context).textPrimary,
                          ),
                        ),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '$estCalories ',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.of(context).carbsOrange,
                                ),
                              ),
                              TextSpan(
                                text: 'kcal',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.of(context).carbsOrange,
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
                        Expanded(
                          child: _NutrientSummaryBox(
                            label: 'Protein',
                            value: '$estProtein g',
                            color: AppColors.of(context).primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _NutrientSummaryBox(
                            label: 'Karbohidrat',
                            value: '$estCarbs g',
                            color: AppColors.of(context).carbsOrange,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _NutrientSummaryBox(
                            label: 'Lemak',
                            value: '$estFat g',
                            color: AppColors.of(context).textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Simpan ke Kategori Waktu Makan',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.of(context).textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                items: _categories
                    .map(
                      (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedCategory = val);
                  }
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveToJournal,
                icon: const Icon(Icons.bookmark_added_outlined, size: 20),
                label: Text(_isSaving ? 'Menyimpan...' : 'Simpan ke Food Journal'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _showReportDialog,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  foregroundColor: AppColors.of(context).textSecondary,
                  side: BorderSide(color: AppColors.of(context).border),
                ),
                icon: const Icon(Icons.flag_outlined, size: 18),
                label: const Text('Laporkan Hasil AI Tidak Tepat'),
              ),
              const SizedBox(height: 14),
              const HealthDisclaimerCard(
                customMessage:
                    'Nilai kalori dan makronutrisi adalah estimasi berbasis AI dan bukan pengganti nasihat medis atau ahli gizi profesional. Gunakan tombol Koreksi atau Laporkan bila hasil kurang tepat.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TextInputDialog extends StatefulWidget {
  final String title;
  final String label;
  final String initialValue;
  final String submitLabel;

  const _TextInputDialog({
    required this.title,
    required this.label,
    required this.initialValue,
    required this.submitLabel,
  });

  @override
  State<_TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<_TextInputDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        widget.title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      content: TextField(
        controller: _controller,
        maxLines: 3,
        minLines: 1,
        decoration: InputDecoration(labelText: widget.label),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          style: ElevatedButton.styleFrom(minimumSize: const Size(110, 42)),
          child: Text(widget.submitLabel),
        ),
      ],
    );
  }
}

class _NutrientSummaryBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _NutrientSummaryBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.of(context).textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
