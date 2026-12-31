const express = require("express");
const router = express.Router();

const SUPPORT_EMAIL =
  process.env.SUPPORT_EMAIL || "support@kelompokkeren.app";

function escapeHtml(text) {
  return String(text)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}

function renderPage(title, bodyHtml) {
  return `<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>${escapeHtml(title)} — AI Calorie Tracker</title>
  <style>
    body { font-family: system-ui, -apple-system, sans-serif; max-width: 760px; margin: 0 auto; padding: 24px 16px; line-height: 1.65; color: #1a1d1e; background: #f8faf9; }
    main { background: #fff; border: 1px solid #e5e9e7; border-radius: 16px; padding: 28px; }
    h1 { color: #0b6e3d; margin-top: 0; }
    h2 { color: #1a1d1e; margin-top: 24px; font-size: 1.15rem; }
    .notice { background: #fef3c7; border-left: 4px solid #d97706; padding: 12px 16px; border-radius: 8px; }
    a { color: #0b6e3d; }
  </style>
</head>
<body>
  <main>${bodyHtml}</main>
</body>
</html>`;
}

router.get("/privacy-policy", (req, res) => {
  res.type("html").send(
    renderPage(
      "Kebijakan Privasi",
      `<h1>Kebijakan Privasi — AI Calorie Tracker</h1>
      <p><strong>Terakhir diperbarui:</strong> 31 Desember 2026</p>
      <p>AI Calorie Tracker (<code>app.project.kelompokkeren</code>) menghormati privasi Anda. Dokumen ini menjelaskan data yang kami kumpulkan, cara penggunaannya, penyimpanan, dan hak penghapusan data Anda.</p>
      <h2>1. Data yang Kami Kumpulkan</h2>
      <ul>
        <li><strong>Data Akun:</strong> Nama lengkap, alamat email, dan UID Firebase Authentication.</li>
        <li><strong>Data Kesehatan &amp; Nutrisi:</strong> Usia, jenis kelamin, tinggi badan, berat badan, riwayat berat badan, tingkat aktivitas, target berat/kalori, jurnal makanan, konsumsi air, dan rencana menu.</li>
        <li><strong>Foto Makanan &amp; Foto Profil:</strong> Foto yang Anda pilih atau ambil secara sadar untuk pengenalan makanan oleh AI atau avatar profil.</li>
      </ul>
      <h2>2. Layanan Pihak Ketiga &amp; Keamanan</h2>
      <ul>
        <li><strong>Firebase (Google):</strong> Autentikasi akun dan penyimpanan basis data Cloud Firestore terenkripsi saat transit (HTTPS/TLS).</li>
        <li><strong>Cloudinary:</strong> Penyimpanan gambar makanan dan foto profil secara aman melalui HTTPS.</li>
        <li><strong>Layanan AI Vision:</strong> Foto makanan diproses untuk menghasilkan estimasi nama makanan, kalori, dan makronutrisi.</li>
      </ul>
      <p>Kami <strong>tidak menjual</strong> data pribadi atau data kesehatan Anda kepada pihak ketiga.</p>
      <h2>3. Penyangkalan Kesehatan</h2>
      <div class="notice">Estimasi BMR, TDEE, kalori, dan makronutrisi dari AI bersifat informatif dan <strong>bukan merupakan nasihat, diagnosis, atau pengganti konsultasi medis profesional</strong>.</div>
      <h2>4. Penghapusan Akun &amp; Data</h2>
      <p>Anda dapat menghapus akun beserta seluruh data terkait secara permanen kapan saja melalui menu <strong>Profil &rarr; Hapus Akun</strong> di dalam aplikasi, atau mengikuti panduan pada halaman <a href="/delete-account">Penghapusan Akun</a>.</p>
      <h2>5. Kontak</h2>
      <p>Pertanyaan terkait privasi dapat dikirimkan ke <a href="mailto:${escapeHtml(SUPPORT_EMAIL)}">${escapeHtml(SUPPORT_EMAIL)}</a>.</p>`
    )
  );
});

router.get("/terms", (req, res) => {
  res.type("html").send(
    renderPage(
      "Syarat & Ketentuan",
      `<h1>Syarat &amp; Ketentuan — AI Calorie Tracker</h1>
      <p><strong>Terakhir diperbarui:</strong> 31 Desember 2026</p>
      <p>Dengan mendaftar dan menggunakan AI Calorie Tracker, Anda menyetujui ketentuan berikut:</p>
      <ul>
        <li>Informasi nutrisi dan estimasi AI hanyalah perkiraan dan bukan saran medis.</li>
        <li>Anda bertanggung jawab menjaga kerahasiaan kredensial akun Anda.</li>
        <li>Anda setuju tidak mengunggah konten ilegal, berbahaya, atau melanggar hak pihak lain.</li>
        <li>Anda dapat berhenti menggunakan layanan dan menghapus akun kapan saja.</li>
      </ul>
      <p>Baca juga <a href="/privacy-policy">Kebijakan Privasi</a> kami.</p>`
    )
  );
});

router.get("/delete-account", (req, res) => {
  res.type("html").send(
    renderPage(
      "Penghapusan Akun & Data",
      `<h1>Permintaan Penghapusan Akun — AI Calorie Tracker</h1>
      <p>Halaman ini disediakan sesuai kebijakan Penghapusan Akun Google Play untuk aplikasi <strong>AI Calorie Tracker</strong> (<code>app.project.kelompokkeren</code>).</p>
      <h2>Cara 1 — Hapus Langsung di Dalam Aplikasi (Instan)</h2>
      <ol>
        <li>Buka aplikasi <strong>AI Calorie Tracker</strong> dan masuk ke akun Anda.</li>
        <li>Buka tab <strong>Profile</strong>.</li>
        <li>Pilih <strong>Hapus Akun</strong> di bagian Pengaturan Akun.</li>
        <li>Konfirmasi kata sandi Anda untuk menyelesaikan penghapusan permanen.</li>
      </ol>
      <h2>Cara 2 — Permintaan Penghapusan Lewat Web / Email</h2>
      <p>Jika Anda sudah menghapus instalasi aplikasi atau tidak dapat masuk, kirim permintaan penghapusan dari alamat email terdaftar Anda ke:</p>
      <p><strong><a href="mailto:${escapeHtml(SUPPORT_EMAIL)}?subject=Permintaan%20Hapus%20Akun%20AI%20Calorie%20Tracker">${escapeHtml(SUPPORT_EMAIL)}</a></strong> dengan subjek <em>Permintaan Hapus Akun AI Calorie Tracker</em>.</p>
      <h2>Data yang Dihapus</h2>
      <ul>
        <li>Akun Firebase Authentication (email &amp; UID).</li>
        <li>Seluruh dokumen profil, jurnal makanan, log air, riwayat berat badan, rencana menu, hasil AI, target harian, ringkasan harian, dan rekomendasi di Cloud Firestore.</li>
        <li>Seluruh foto makanan dan foto profil yang tersimpan di Cloudinary.</li>
      </ul>
      <p>Permintaan via email diproses maksimal dalam <strong>7 hari kerja</strong>. Tidak ada data pribadi yang disimpan setelah penghapusan selesai.</p>`
    )
  );
});

module.exports = router;
