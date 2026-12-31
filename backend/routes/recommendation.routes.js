const express = require("express");
const router = express.Router();
const { verifyToken } = require("../middleware/auth.middleware");

const {
  getRecommendations,
  getRecommendationById,
} = require("../services/recommendation.service");

router.get("/", verifyToken, async (req, res, next) => {
  try {
    const data = await getRecommendations(req.user.uid);
    return res.status(200).json({ success: true, data });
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

// Klien tidak diizinkan membuat/menghapus rekomendasi secara langsung (selaras firestore.rules)
router.post("/", verifyToken, (req, res) => {
  return res.status(403).json({
    success: false,
    message: "Rekomendasi hanya dibuat oleh layanan server/AI",
  });
});

router.delete("/:recommendationId", verifyToken, (req, res) => {
  return res.status(403).json({
    success: false,
    message: "Rekomendasi dikelola oleh server",
  });
});

module.exports = router;
