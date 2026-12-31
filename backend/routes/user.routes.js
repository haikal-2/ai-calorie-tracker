const express = require("express");
const { verifyToken } = require("../middleware/auth.middleware");

const {
  getUserProfile,
  createUserProfile,
  updateUserProfile,
} = require("../services/user.service");

const router = express.Router();

router.get("/", verifyToken, async (req, res, next) => {
  try {
    const profile = await getUserProfile(req.user.uid);

    if (!profile) {
      return res.status(404).json({
        success: false,
        message: "Profil pengguna tidak ditemukan",
      });
    }

    return res.status(200).json({
      success: true,
      message: "Profil pengguna berhasil ditemukan",
      data: profile,
    });
  } catch (error) {
    return next(error);
  }
});

router.post("/", verifyToken, async (req, res, next) => {
  try {
    const profile = await createUserProfile(req.user.uid, {
      ...req.body,
      email: req.user.email,
    });

    return res.status(201).json({
      success: true,
      message: "Profil pengguna berhasil dibuat",
      data: profile,
    });
  } catch (error) {
    return next(error);
  }
});

router.patch("/", verifyToken, async (req, res, next) => {
  try {
    const profile = await updateUserProfile(req.user.uid, req.body);

    return res.status(200).json({
      success: true,
      message: "Profil pengguna berhasil diperbarui",
      data: profile,
    });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
