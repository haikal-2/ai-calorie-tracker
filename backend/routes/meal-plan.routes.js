const express = require("express");
const router = express.Router();
const { verifyToken } = require("../middleware/auth.middleware");

const {
  createMealPlan,
  getMealPlans,
  updateMealPlan,
  deleteMealPlan,
} = require("../services/meal-plan.service");

router.get("/", verifyToken, async (req, res, next) => {
  try {
    const data = await getMealPlans(req.user.uid);
    return res.status(200).json({ success: true, data });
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
