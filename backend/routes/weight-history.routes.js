const express = require("express");
const router = express.Router();
const { verifyToken } = require("../middleware/auth.middleware");

const {
  createWeightHistory,
  getWeightHistory,
  updateWeightHistory,
  deleteWeightHistory,
} = require("../services/weight-history.service");

router.get("/", verifyToken, async (req, res, next) => {
  try {
    const data = await getWeightHistory(req.user.uid);
    return res.status(200).json({ success: true, data });
  } catch (error) {
    return next(error);
  }
});

router.post("/", verifyToken, async (req, res, next) => {
  try {
    const data = await createWeightHistory(req.user.uid, req.body);
    return res.status(201).json({
      success: true,
      message: "Riwayat berat badan berhasil dibuat",
      data,
    });
  } catch (error) {
    return next(error);
  }
});

router.patch("/:weightId", verifyToken, async (req, res, next) => {
  try {
    const data = await updateWeightHistory(
      req.user.uid,
      req.params.weightId,
      req.body
    );
    return res.status(200).json({
      success: true,
      message: "Riwayat berat badan berhasil diperbarui",
      data,
    });
  } catch (error) {
    return next(error);
  }
});

router.delete("/:weightId", verifyToken, async (req, res, next) => {
  try {
    const data = await deleteWeightHistory(req.user.uid, req.params.weightId);
    return res.status(200).json(data);
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
