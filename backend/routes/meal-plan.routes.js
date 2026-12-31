const express = require("express");
const router = express.Router();
const { verifyToken } = require("../middleware/auth.middleware");

const {
  createMealPlan,
  getMealPlans,
  updateMealPlan,
  deleteMealPlan,
} = require("../services/meal-plan.service");
const { getUserProfile } = require("../services/user.service");
const { generateDailyMealPlan } = require("../services/gemini-ai.service");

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
    const data = await getMealPlans(req.user.uid);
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

    const date = req.body?.date || new Date().toISOString().slice(0, 10);
    const targetCalories = computeCalorieTarget(profile);
    const plan = await generateDailyMealPlan({ profile, date, targetCalories });

    const existing = await getMealPlans(req.user.uid);
    const sameDay = existing.find((p) => p.date === date);

    const saved = sameDay
      ? await updateMealPlan(req.user.uid, sameDay.mealPlanId, {
          meals: plan.meals,
          totalCalories: plan.totalCalories,
        })
      : await createMealPlan(req.user.uid, plan);

    return res.status(201).json({
      success: true,
      message: "Rencana menu AI berhasil dibuat",
      data: saved,
    });
  } catch (error) {
    return next(error);
  }
});

router.post("/", verifyToken, async (req, res, next) => {
  try {
    const data = await createMealPlan(req.user.uid, req.body);
    return res.status(201).json({
      success: true,
      message: "Meal plan berhasil dibuat",
      data,
    });
  } catch (error) {
    return next(error);
  }
});

router.patch("/:mealPlanId", verifyToken, async (req, res, next) => {
  try {
    const data = await updateMealPlan(
      req.user.uid,
      req.params.mealPlanId,
      req.body
    );
    return res.status(200).json({
      success: true,
      message: "Meal plan berhasil diperbarui",
      data,
    });
  } catch (error) {
    return next(error);
  }
});

router.delete("/:mealPlanId", verifyToken, async (req, res, next) => {
  try {
    const data = await deleteMealPlan(req.user.uid, req.params.mealPlanId);
    return res.status(200).json(data);
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
