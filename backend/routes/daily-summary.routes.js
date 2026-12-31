const express = require("express");
const router = express.Router();

const { verifyToken } = require("../middleware/auth.middleware");

const {
  getDailySummary,
  recalculateDailySummary,
  getDailySummaryHistory,
} = require("../services/daily-summary.service");

// GET: Membaca ringkasan harian (dihitung server jika belum ada)
router.get("/", verifyToken, async (req, res, next) => {
  try {
    const { date } = req.query;

    let result = await getDailySummary(req.user.uid, date);
    if (!result) {
      result = await recalculateDailySummary(req.user.uid, date);
    }

    return res.status(200).json({
      success: true,
      message: "Ringkasan harian berhasil ditemukan",
      data: result,
    });
  } catch (error) {
    return next(error);
  }
});

// GET: Membaca riwayat ringkasan harian (mis. 7 hari terakhir)
router.get("/history", verifyToken, async (req, res, next) => {
  try {
    const result = await getDailySummaryHistory(req.user.uid, req.query.days);
    return res.status(200).json({
      success: true,
      data: result,
    });
  } catch (error) {
    return next(error);
  }
});

// POST diblokir untuk klien langsung — ringkasan harian dihitung otomatis dari food_logs
router.post("/", verifyToken, (req, res) => {
  return res.status(403).json({
    success: false,
    message:
      "Ringkasan harian dihitung otomatis oleh server dari food_logs dan tidak dapat ditulis langsung oleh klien",
  });
});

module.exports = router;
