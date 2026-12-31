import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ai_calorie_tracker/core/app_config.dart';
import 'package:ai_calorie_tracker/screens/profile/legal_document_screen.dart';

class LegalLauncher {
  LegalLauncher._();

  static const String _lastUpdated = '31 Desember 2026';

  static Future<bool> _tryLaunchExternalHttps(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return false;
    }
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<void> openPrivacyPolicy(BuildContext context) async {
    final url = AppConfig.privacyPolicyUrl;
    if (url.isNotEmpty && await _tryLaunchExternalHttps(url)) {
      return;
    }
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LegalDocumentScreen(
          title: 'Kebijakan Privasi',
          lastUpdated: _lastUpdated,
          sections: [
            LegalSection(
              heading: '1. Data yang Kami Kumpulkan',
              body:
                  'AI Calorie Tracker (app.project.kelompokkeren) mengumpulkan data akun (nama lengkap, email, UID Firebase), data kesehatan & nutrisi (usia, jenis kelamin, tinggi/berat badan, riwayat berat, tingkat aktivitas, target kalori, jurnal makanan, konsumsi air, meal plan), serta foto makanan dan foto profil yang Anda pilih secara sadar.',
            ),
            LegalSection(
              heading: '2. Layanan Pihak Ketiga & Keamanan',
              body:
                  'Kami menggunakan Firebase (Google) untuk autentikasi dan Cloud Firestore, Cloudinary untuk penyimpanan gambar melalui HTTPS, serta Google Gemini API di sisi server untuk analisis nutrisi foto makanan. Seluruh komunikasi dienkripsi saat transit (HTTPS/TLS). Kami tidak menjual data pribadi atau data kesehatan Anda.',
            ),
            LegalSection(
              heading: '3. Penyangkalan Kesehatan',
              body:
                  'Estimasi BMR, TDEE, kalori, dan makronutrisi bersifat informatif untuk kebugaran umum dan bukan nasihat, diagnosis, atau pengganti konsultasi medis profesional.',
            ),
            LegalSection(
              heading: '4. Penghapusan Akun & Data',
              body:
                  'Anda dapat menghapus akun beserta seluruh data Firestore, foto Cloudinary, dan akun Firebase Auth secara permanen kapan saja melalui menu Profil -> Hapus Akun Permanen atau melalui halaman web Penghapusan Akun.',
            ),
            LegalSection(
              heading: '5. Kontak Privasi',
              body:
                  'Untuk pertanyaan terkait privasi atau permintaan penghapusan data, hubungi support@kelompokkeren.app.',
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> openTerms(BuildContext context) async {
    final url = AppConfig.termsUrl;
    if (url.isNotEmpty && await _tryLaunchExternalHttps(url)) {
      return;
    }
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LegalDocumentScreen(
          title: 'Syarat & Ketentuan',
          lastUpdated: _lastUpdated,
          sections: [
            LegalSection(
              heading: '1. Penggunaan Layanan',
              body:
                  'Dengan mendaftar dan menggunakan AI Calorie Tracker, Anda menyetujui bahwa estimasi kalori dan nutrisi dari AI hanyalah perkiraan dan bukan saran medis profesional.',
            ),
            LegalSection(
              heading: '2. Keamanan Akun',
              body:
                  'Anda bertanggung jawab menjaga kerahasiaan kata sandi dan keamanan akses akun Anda.',
            ),
            LegalSection(
              heading: '3. Konten yang Diunggah',
              body:
                  'Anda setuju tidak mengunggah gambar ilegal, berbahaya, atau melanggar hak pihak lain. Anda dapat melaporkan hasil AI yang kurang akurat langsung di dalam aplikasi.',
            ),
            LegalSection(
              heading: '4. Penghentian & Penghapusan Akun',
              body:
                  'Anda bebas berhenti menggunakan aplikasi dan menghapus seluruh data akun secara permanen kapan saja.',
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> openDeleteAccountWeb(BuildContext context) async {
    final url = AppConfig.deleteAccountUrl;
    if (url.isNotEmpty && await _tryLaunchExternalHttps(url)) {
      return;
    }
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LegalDocumentScreen(
          title: 'Penghapusan Akun & Data',
          lastUpdated: _lastUpdated,
          externalUrlNote:
              'Versi web halaman ini tersedia pada endpoint /delete-account di domain HTTPS backend produksi Anda untuk dimasukkan ke Google Play Console.',
          sections: [
            LegalSection(
              heading: 'Cara 1 — Hapus Langsung di Aplikasi (Instan)',
              body:
                  'Masuk ke akun Anda -> buka tab Profile -> pilih "Hapus Akun Permanen" -> masukkan kata sandi untuk verifikasi ulang -> konfirmasi penghapusan.',
            ),
            LegalSection(
              heading: 'Cara 2 — Permintaan Lewat Web / Email',
              body:
                  'Jika Anda sudah menghapus instalasi aplikasi atau tidak dapat masuk, kirim email dari alamat terdaftar Anda ke support@kelompokkeren.app dengan subjek "Permintaan Hapus Akun AI Calorie Tracker". Permintaan diproses maksimal 7 hari kerja.',
            ),
            LegalSection(
              heading: 'Data yang Dihapus Permanen',
              body:
                  'Akun Firebase Authentication, profil pengguna, seluruh jurnal makanan, catatan air, riwayat berat badan, meal plan, hasil AI, target & ringkasan harian, rekomendasi, serta seluruh foto makanan dan foto profil di Cloudinary.',
            ),
          ],
        ),
      ),
    );
  }
}
