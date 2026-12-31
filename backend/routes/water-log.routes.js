const express = require("express");
const router = express.Router();
const { verifyToken } = require("../middleware/auth.middleware");

const {
  createWaterLog,
  getWaterLogs,
  updateWaterLog,
  deleteWaterLog,
} = require("../services/water-log.service");

router.get("/", verifyToken, async (req, res, next) => {
  try {
    const data = await getWaterLogs(req.user.uid);
    return res.status(200).json({ success: true, data });
  } catch (error) {
    return next(error);
  }
});

router.post("/", verifyToken, async (req, res, next) => {
  try {
    const data = await createWaterLog(req.user.uid, req.body);
    return res.status(201).json({
      success: true,
      message: "Catatan konsumsi air berhasil dibuat",
      data,
    });
  } catch (error) {
    return next(error);
  }
});

router.patch("/:waterLogId", verifyToken, async (req, res, next) => {
  try {
    const data = await updateWaterLog(
      req.user.uid,
      req.params.waterLogId,
      req.body
    );
    return res.status(200).json({
      success: true,
      message: "Catatan konsumsi air berhasil diperbarui",
      data,
    });
  } catch (error) {
    return next(error);
  }
});

router.delete("/:waterLogId", verifyToken, async (req, res, next) => {
  try {
    const data = await deleteWaterLog(req.user.uid, req.params.waterLogId);
    return res.status(200).json(data);
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
