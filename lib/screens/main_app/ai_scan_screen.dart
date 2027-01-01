import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ai_calorie_tracker/core/app_colors.dart';
import 'package:ai_calorie_tracker/core/app_config.dart';
import 'package:ai_calorie_tracker/screens/main_app/calorie_estimation_screen.dart';
import 'package:ai_calorie_tracker/services/api_client.dart';
import 'package:ai_calorie_tracker/services/permission_service.dart';

class AiScanScreen extends StatefulWidget {
  const AiScanScreen({super.key});

  @override
  State<AiScanScreen> createState() => _AiScanScreenState();
}

class _AiScanScreenState extends State<AiScanScreen> {
  final ImagePicker _picker = ImagePicker();

  Uint8List? _selectedBytes;
  String? _selectedFilename;
  String _selectedMimeType = 'image/jpeg';

  bool _isAnalyzing = false;
  String? _errorMessage;
  _AiAnalysisView? _result;

  Future<void> _pickImage(ImageSource source) async {
    setState(() => _errorMessage = null);

    if (source == ImageSource.camera) {
      final granted = await PermissionService.instance.ensureCameraPermission(
        context,
      );
      if (!granted || !mounted) return;
    }

    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );

      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.lengthInBytes > 5 * 1024 * 1024) {
        if (!mounted) return;
        setState(() {
          _errorMessage = 'Ukuran foto melebihi batas 5 MB. Pilih foto lain.';
        });
        return;
      }

      final lower = file.name.toLowerCase();
      final mime = lower.endsWith('.png')
          ? 'image/png'
          : lower.endsWith('.webp')
          ? 'image/webp'
          : 'image/jpeg';

      if (!mounted) return;
      setState(() {
        _selectedBytes = bytes;
        _selectedFilename = file.name;
        _selectedMimeType = mime;
        _result = null;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = source == ImageSource.camera
            ? 'Gagal membuka kamera. Pastikan izin kamera aktif di Pengaturan perangkat.'
            : 'Gagal membuka galeri foto. Silakan coba lagi.';
      });
    }
  }

  Future<void> _analyzeSelectedImage() async {
    if (_selectedBytes == null || _isAnalyzing) return;

    if (!AppConfig.isBackendConfigured) {
      setState(() {
        _errorMessage =
            'Server AI belum dikonfigurasi (API_BASE_URL belum diatur saat build).';
      });
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _errorMessage = null;
    });

    try {
      final uploadRes = await ApiClient.instance.uploadImage(
        bytes: _selectedBytes!,
        filename: _selectedFilename ?? 'food.jpg',
        mimeType: _selectedMimeType,
        isProfile: false,
      );
      final uploadData = (uploadRes['data'] as Map<String, dynamic>?) ?? {};
      final imageUrl = (uploadData['imageUrl'] as String?) ?? '';
      if (imageUrl.isEmpty) {
        throw const ApiException('Server tidak mengembalikan URL foto.');
      }

      final aiData = await ApiClient.instance.analyzeFoodImage(imageUrl);
      final rawIngredients = (aiData['ingredients'] as List?) ?? [];

      if (!mounted) return;
      setState(() {
        _result = _AiAnalysisView(
          resultId: (aiData['resultId'] ?? '').toString(),
          imageUrl: imageUrl,
          foodName: (aiData['finalFood'] ?? aiData['predictedFood'] ?? 'Makanan')
              .toString(),
          confidence: ((aiData['confidence'] as num?)?.toDouble() ?? 0.0),
          portionLabel: (aiData['portionLabel'] as String?) ??
              '1 Porsi (${((aiData['servingSize'] as num?)?.round() ?? 150)} g)',
          servingSize: (aiData['servingSize'] as num?)?.toDouble() ?? 150,
          calories: (aiData['calories'] as num?)?.round() ?? 0,
          protein: (aiData['protein'] as num?)?.round() ?? 0,
          carbs: (aiData['carbs'] as num?)?.round() ?? 0,
          fat: (aiData['fat'] as num?)?.round() ?? 0,
          ingredients: rawIngredients.map((e) => e.toString()).toList(),
        );
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal menganalisis foto makanan. Silakan coba lagi.';
      });
    } finally {
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final res = _result;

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
                      'AI Food Recognition',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.of(context).textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.of(context).primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'AI Vision',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.of(context).primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Pratinjau Foto Makanan
              Container(
                height: 230,
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFF1F2923),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.of(context).primary, width: 2),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_selectedBytes != null)
                      Image.memory(_selectedBytes!, fit: BoxFit.cover)
                    else
                      const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.photo_camera_outlined,
                              color: Colors.white70,
                              size: 46,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Ambil foto atau pilih dari galeri',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_isAnalyzing)
                      Container(
                        color: Colors.black54,
                        child: const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(color: Colors.white),
                              SizedBox(height: 12),
                              Text(
                                'Mengunggah & menganalisis dengan AI...',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Tombol Ambil Foto & Pilih Galeri (Photo Picker)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isAnalyzing
                          ? null
                          : () => _pickImage(ImageSource.camera),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        backgroundColor: AppColors.of(context).surface,
                        side: BorderSide(color: AppColors.of(context).border),
                      ),
                      icon: Icon(
                        Icons.camera_alt_outlined,
                        size: 18,
                        color: AppColors.of(context).primary,
                      ),
                      label: Text(
                        'Ambil Foto',
                        style: TextStyle(color: AppColors.of(context).textPrimary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isAnalyzing
                          ? null
                          : () => _pickImage(ImageSource.gallery),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        backgroundColor: AppColors.of(context).surface,
                        side: BorderSide(color: AppColors.of(context).border),
                      ),
                      icon: Icon(
                        Icons.photo_library_outlined,
                        size: 18,
                        color: AppColors.of(context).primary,
                      ),
                      label: Text(
                        'Upload Galeri',
                        style: TextStyle(color: AppColors.of(context).textPrimary),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              ElevatedButton.icon(
                onPressed: (_selectedBytes == null || _isAnalyzing)
                    ? null
                    : _analyzeSelectedImage,
                icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                label: const Text('Analisis Makanan dengan AI'),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.of(context).dangerLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _errorMessage!,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.of(context).dangerRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_selectedBytes != null) ...[
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _isAnalyzing ? null : _analyzeSelectedImage,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            foregroundColor: AppColors.of(context).dangerRed,
                          ),
                          child: const Text('Coba Analisis Lagi'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              if (res != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.of(context).surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.of(context).primaryBorder,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: AppColors.of(context).primaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.of(context).primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hasil Identifikasi AI (Keyakinan ${(res.confidence * 100).round()}%)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.of(context).primary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  res.foodName,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.of(context).textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (res.ingredients.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: res.ingredients.map((item) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.of(context).primaryLight,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                item,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.of(context).primary,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CalorieEstimationScreen(
                                resultId: res.resultId,
                                imageUrl: res.imageUrl,
                                previewBytes: _selectedBytes,
                                foodName: res.foodName,
                                basePortionLabel: res.portionLabel,
                                baseServingSize: res.servingSize,
                                baseCalories: res.calories,
                                baseProtein: res.protein,
                                baseCarbs: res.carbs,
                                baseFat: res.fat,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Lihat Estimasi Kalori & Nutrisi'),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Catatan: Estimasi nutrisi oleh AI bersifat perkiraan dan bukan nasihat medis. Anda dapat mengoreksi porsi atau melaporkan hasil yang kurang tepat pada layar berikutnya.',
                style: TextStyle(
                  fontSize: 11,
                  height: 1.4,
                  color: AppColors.of(context).textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AiAnalysisView {
  final String resultId;
  final String imageUrl;
  final String foodName;
  final double confidence;
  final String portionLabel;
  final double servingSize;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final List<String> ingredients;

  const _AiAnalysisView({
    required this.resultId,
    required this.imageUrl,
    required this.foodName,
    required this.confidence,
    required this.portionLabel,
    required this.servingSize,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.ingredients,
  });
}
