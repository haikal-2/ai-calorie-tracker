
const express = require("express");
const { verifyToken } = require("../middleware/auth.middleware");

const {
  getUserProfile,
  createUserProfile,
  updateUserProfile,
} = require("../services/user.service");

const router = express.Router();

// MEMBACA PROFIL PENGGUNA
router.get("/", verifyToken, async (req, res) => {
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
    return res.status(500).json({
      success: false,
      message: "Gagal membaca profil pengguna",
    });
  }
});

// MEMBUAT PROFIL PENGGUNA
router.post("/", verifyToken, async (req, res) => {
  try {
    const profile = await createUserProfile(
      req.user.uid,
      {
        ...req.body,
        email: req.user.email,
      }
    );

    return res.status(201).json({
      success: true,
      message: "Profil pengguna berhasil dibuat",
      data: profile,
    });
  } catch (error) {
    const isClientError =
      error.message === "Profil pengguna sudah tersedia" ||
      error.message.includes("wajib") ||
      error.message.includes("tidak valid") ||
      error.message.includes("tidak boleh kosong") ||
      error.message.includes("harus berupa") ||
      error.message.startsWith("Field tidak diizinkan:");

    return res.status(isClientError ? 400 : 500).json({
      success: false,
      message: isClientError
        ? error.message
        : "Gagal membuat profil pengguna",
    });
  }
});

// MEMPERBARUI PROFIL PENGGUNA
router.patch("/", verifyToken, async (req, res) => {
  try {
    const profile = await updateUserProfile(
      req.user.uid,
      req.body
    );

    return res.status(200).json({
      success: true,
      message: "Profil pengguna berhasil diperbarui",
      data: profile,
    });
  } catch (error) {
    const isClientError =
      error.message === "Profil pengguna tidak ditemukan" ||
      error.message === "Tidak ada data yang diperbarui" ||
      error.message.includes("wajib") ||
      error.message.includes("tidak valid") ||
      error.message.includes("harus berupa") ||
      error.message.startsWith("Field tidak diizinkan:");

    return res.status(isClientError ? 400 : 500).json({
      success: false,
      message: isClientError
        ? error.message
        : "Gagal memperbarui profil pengguna",
    });
  }
});

module.exports = router;
