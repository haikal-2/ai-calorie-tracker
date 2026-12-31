const express = require("express");
const router = express.Router();
const { verifyToken } = require("../middleware/auth.middleware");

const {
  createRecommendation,
  getRecommendations,
  getRecommendationById,
  deleteRecommendation,
} = require("../services/recommendation.service");
const { getUserProfile } = require("../services/user.service");
const { getFoodLogs } = require("../services/food-log.service");
const {
  generatePersonalizedRecommendations,
} = require("../services/gemini-ai.service");

function computeCalorieTarget(profile) {
  const base =
    10 * profile.weightKg + 6.25 * profile.heightCm - 5 * profile.age;
  const bmr =
    profile.gender === "Pria" || profile.gender === "Laki-laki"
      ? base + 5
      : base - 161;
  const mult =
    {
      "Sangat Ringan": 1.2,
      "Aktivitas Ringan": 1.375,
      "Cukup Aktif": 1.55,
      "Sangat Aktif": 1.725,
    }[profile.activityLevel] || 1.55;
  const tdee = Math.round(bmr * mult);
  const adj =
    profile.goal === "Menurunkan Berat Badan"
      ? -450
      : profile.goal === "Menaikkan Berat Badan"
      ? 400
      : 0;
  return Math.max(1200, tdee + adj);
}

router.get("/", verifyToken, async (req, res, next) => {
  try {
    const data = await getRecommendations(req.user.uid);
    return res.status(200).json({ success: true, data });
  } catch (error) {
    return next(error);
  }
});

router.post("/generate", verifyToken, async (req, res, next) => {
  try {
    const profile = await getUserProfile(req.user.uid);
    if (!profile) {
      return res.status(404).json({
        success: false,
        message: "Lengkapi profil pengguna terlebih dahulu",
      });
    }

    const calorieTarget = computeCalorieTarget(profile);
    const today = new Date().toISOString().slice(0, 10);
    const allLogs = await getFoodLogs(req.user.uid);
    const todayFoods = allLogs.filter((f) => f.localDate === today);
    const consumed = todayFoods.reduce((s, f) => s + (Number(f.calories) || 0), 0);
    const remainingCalories =
      typeof req.body?.remainingCalories === "number" &&
      req.body.remainingCalories >= 0
        ? req.body.remainingCalories
        : Math.max(0, calorieTarget - consumed);

    const generated = await generatePersonalizedRecommendations({
      profile: { ...profile, calorieTarget },
      remainingCalories,
      todayFoods,
    });

    const existing = await getRecommendations(req.user.uid);
    for (const old of existing) {
      await deleteRecommendation(req.user.uid, old.recommendationId);
    }

    const saved = [];
    for (const item of generated) {
      saved.push(await createRecommendation(req.user.uid, item));
    }

    return res.status(201).json({
      success: true,
      message: "Rekomendasi makanan AI berhasil dibuat",
      data: saved,
    });
  } catch (error) {
    return next(error);
  }
});

router.get("/:recommendationId", verifyToken, async (req, res, next) => {
  try {
    const data = await getRecommendationById(
      req.user.uid,
      req.params.recommendationId
    );

    if (!data) {
      return res.status(404).json({
        success: false,
        message: "Rekomendasi tidak ditemukan",
      });
    }

    return res.status(200).json({ success: true, data });
  } catch (error) {
    return next(error);
  }
});

router.post("/", verifyToken, (req, res) => {
  return res.status(403).json({
    success: false,
    message: "Gunakan POST /api/recommendations/generate untuk membuat rekomendasi AI",
  });
});

router.delete("/:recommendationId", verifyToken, (req, res) => {
  return res.status(403).json({
    success: false,
    message: "Rekomendasi dikelola oleh server",
  });
});

module.exports = router;
