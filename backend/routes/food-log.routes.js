const express = require("express");
const router = express.Router();

const { verifyToken } = require("../middleware/auth.middleware");

const {
  createFoodLog,
  getFoodLogs,
  updateFoodLog,
  deleteFoodLog,
} = require("../services/food-log.service");

function normalizeConsumedAt(data) {
  const normalized = { ...data };

  if (typeof normalized.consumedAt === "string") {
    const date = new Date(normalized.consumedAt);

    if (Number.isNaN(date.getTime())) {
      throw new Error("Format consumedAt tidak valid");
    }

    normalized.consumedAt = date;
  }

  return normalized;
}

router.get("/", verifyToken, async (req, res, next) => {
  try {
    const result = await getFoodLogs(req.user.uid);
    return res.status(200).json({ success: true, data: result });
  } catch (error) {
    return next(error);
  }
});

router.post("/", verifyToken, async (req, res, next) => {
  try {
    const foodData = normalizeConsumedAt(req.body);
    const result = await createFoodLog(req.user.uid, foodData);
    return res.status(201).json({
      success: true,
      message: "Food log berhasil dibuat",
      data: result,
    });
  } catch (error) {
    return next(error);
  }
});

router.patch("/:logId", verifyToken, async (req, res, next) => {
  try {
    const updates = normalizeConsumedAt(req.body);
    const result = await updateFoodLog(req.user.uid, req.params.logId, updates);
    return res.status(200).json({
      success: true,
      message: "Food log berhasil diperbarui",
      data: result,
    });
  } catch (error) {
    return next(error);
  }
});

router.delete("/:logId", verifyToken, async (req, res, next) => {
  try {
    const result = await deleteFoodLog(req.user.uid, req.params.logId);
    return res.status(200).json(result);
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
