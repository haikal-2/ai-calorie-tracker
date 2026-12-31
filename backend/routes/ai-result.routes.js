const express = require("express");
const router = express.Router();
const { verifyToken } = require("../middleware/auth.middleware");

const {
  createAIResult,
  getAIResults,
  getAIResultById,
  updateAIResult,
  reportAIResult,
  deleteAIResult,
} = require("../services/ai-result.service");
const { analyzeFoodImageFromUrl } = require("../services/gemini-ai.service");

router.get("/", verifyToken, async (req, res, next) => {
  try {
    const data = await getAIResults(req.user.uid);
    return res.status(200).json({ success: true, data });
  } catch (error) {
    return next(error);
  }
});

router.get("/:resultId", verifyToken, async (req, res, next) => {
  try {
    const data = await getAIResultById(req.user.uid, req.params.resultId);

    if (!data) {
      return res.status(404).json({
        success: false,
        message: "Hasil AI tidak ditemukan",
      });
    }

    return res.status(200).json({ success: true, data });
  } catch (error) {
    return next(error);
  }
});

router.post("/analyze", verifyToken, async (req, res, next) => {
  try {
    const { imageUrl } = req.body || {};
    const analysis = await analyzeFoodImageFromUrl(imageUrl);
    const saved = await createAIResult(req.user.uid, {
      imageUrl,
      predictedFood: analysis.predictedFood,
      finalFood: analysis.predictedFood,
      confidence: analysis.confidence,
      servingSize: analysis.servingSize,
      calories: analysis.calories,
      protein: analysis.protein,
      carbs: analysis.carbs,
      fat: analysis.fat,
      ingredients: analysis.ingredients,
    });

    return res.status(201).json({
      success: true,
      message: "Foto makanan berhasil dianalisis oleh AI",
      data: {
        ...saved,
        portionLabel: analysis.portionLabel,
      },
    });
  } catch (error) {
    return next(error);
  }
});

router.post("/", verifyToken, async (req, res, next) => {
  try {
    const data = await createAIResult(req.user.uid, req.body);
    return res.status(201).json({
      success: true,
      message: "Hasil AI berhasil disimpan",
      data,
    });
  } catch (error) {
    return next(error);
  }
});

router.patch("/:resultId", verifyToken, async (req, res, next) => {
  try {
    const data = await updateAIResult(req.user.uid, req.params.resultId, req.body);
    return res.status(200).json({
      success: true,
      message: "Hasil AI berhasil dikoreksi",
      data,
    });
  } catch (error) {
    return next(error);
  }
});

router.post("/:resultId/report", verifyToken, async (req, res, next) => {
  try {
    const data = await reportAIResult(
      req.user.uid,
      req.params.resultId,
      req.body?.reason
    );
    return res.status(200).json({
      success: true,
      message: "Laporan hasil AI diterima",
      data,
    });
  } catch (error) {
    return next(error);
  }
});

router.delete("/:resultId", verifyToken, async (req, res, next) => {
  try {
    const data = await deleteAIResult(req.user.uid, req.params.resultId);
    return res.status(200).json(data);
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
