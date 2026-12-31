const express = require("express");
const router = express.Router();

const { verifyToken } = require("../middleware/auth.middleware");
const { getUserProfile } = require("../services/user.service");
const {
  getDailyTarget,
  createDailyTarget,
  updateDailyTarget,
} = require("../services/daily-target.service");

function computeTargetFromProfile(profile) {
  const base =
    10 * profile.weightKg + 6.25 * profile.heightCm - 5 * profile.age;
  const bmr = Math.round(
    profile.gender === "Pria" || profile.gender === "Laki-laki"
      ? base + 5
      : base - 161
  );

  const multipliers = {
    "Sangat Ringan": 1.2,
    "Aktivitas Ringan": 1.375,
    "Cukup Aktif": 1.55,
    "Sangat Aktif": 1.725,
    light: 1.375,
    moderate: 1.55,
  };
  const multiplier = multipliers[profile.activityLevel] || 1.55;
  const tdee = Math.round(bmr * multiplier);

  let adjustment = 0;
  if (profile.goal === "Menurunkan Berat Badan") adjustment = -450;
  else if (profile.goal === "Menaikkan Berat Badan") adjustment = 400;

  const calorieTarget = Math.max(1200, tdee + adjustment);
  return {
    calorieTarget,
    proteinTarget: Math.round((calorieTarget * 0.23) / 4),
    carbsTarget: Math.round((calorieTarget * 0.45) / 4),
    fatTarget: Math.round((calorieTarget * 0.3) / 9),
  };
}

// GET: Membaca target harian (otomatis dihitung dari profil jika belum ada)
router.get("/", verifyToken, async (req, res, next) => {
  try {
    const { date } = req.query;
    let result = await getDailyTarget(req.user.uid, date);

    if (!result) {
      const profile = await getUserProfile(req.user.uid);
      if (!profile) {
        return res.status(404).json({
          success: false,
          message: "Profil pengguna belum tersedia untuk menghitung target harian",
        });
      }
      result = await createDailyTarget(
        req.user.uid,
        date,
        computeTargetFromProfile(profile)
      );
    }

    return res.status(200).json({
      success: true,
      message: "Target harian berhasil ditemukan",
      data: result,
    });
  } catch (error) {
    return next(error);
  }
});

// POST /sync: Hitung ulang target harian di server berdasarkan profil terbaru
router.post("/sync", verifyToken, async (req, res, next) => {
  try {
    const date = req.body?.date || new Date().toISOString().slice(0, 10);
    const profile = await getUserProfile(req.user.uid);
    if (!profile) {
      return res.status(404).json({
        success: false,
        message: "Profil pengguna tidak ditemukan",
      });
    }

    const computed = computeTargetFromProfile(profile);
    const existing = await getDailyTarget(req.user.uid, date);
    const result = existing
      ? await updateDailyTarget(req.user.uid, date, computed)
      : await createDailyTarget(req.user.uid, date, computed);

    return res.status(200).json({
      success: true,
      message: "Target harian berhasil disinkronkan dari profil",
      data: result,
    });
  } catch (error) {
    return next(error);
  }
});

// Klien tidak diizinkan menulis target mentah secara langsung (selaras dengan firestore.rules)
router.post("/", verifyToken, (req, res) => {
  return res.status(403).json({
    success: false,
    message:
      "Target harian dihitung server dari profil pengguna. Gunakan POST /api/daily-target/sync",
  });
});

router.patch("/", verifyToken, (req, res) => {
  return res.status(403).json({
    success: false,
    message:
      "Target harian dihitung server dari profil pengguna. Perbarui profil lalu panggil POST /api/daily-target/sync",
  });
});

module.exports = router;
