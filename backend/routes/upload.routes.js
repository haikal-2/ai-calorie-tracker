const express = require("express");

const { verifyToken } = require("../middleware/auth.middleware");
const { uploadFoodImage } = require("../middleware/upload.middleware");
const cloudinary = require("../config/cloudinary");
const logger = require("../utils/logger");

const router = express.Router();

async function handleImageUpload(req, res, folderPrefix, successMessage) {
  if (!req.file) {
    return res.status(400).json({
      success: false,
      message: "File gambar wajib diunggah",
    });
  }

  const {
    CLOUDINARY_CLOUD_NAME,
    CLOUDINARY_API_KEY,
    CLOUDINARY_API_SECRET,
  } = process.env;

  if (
    !CLOUDINARY_CLOUD_NAME ||
    !CLOUDINARY_API_KEY ||
    !CLOUDINARY_API_SECRET
  ) {
    return res.status(500).json({
      success: false,
      message: "Konfigurasi Cloudinary belum lengkap",
    });
  }

  try {
    const result = await new Promise((resolve, reject) => {
      const stream = cloudinary.uploader.upload_stream(
        {
          folder: `${folderPrefix}/${req.user.uid}`,
          resource_type: "image",
        },
        (error, uploadResult) => {
          if (error) {
            return reject(error);
          }

          resolve(uploadResult);
        }
      );

      stream.end(req.file.buffer);
    });

    return res.status(201).json({
      success: true,
      message: successMessage,
      data: {
        imageUrl: result.secure_url,
        publicId: result.public_id,
        format: result.format,
        bytes: result.bytes,
      },
    });
  } catch (error) {
    logger.error(
      { folderPrefix, err: { message: error.message } },
      "Cloudinary image upload failed"
    );
    return res.status(500).json({
      success: false,
      message: "Gagal mengunggah gambar",
    });
  }
}

// UPLOAD FOTO MAKANAN
router.post("/food-image", verifyToken, uploadFoodImage, (req, res) =>
  handleImageUpload(req, res, "food_images", "Foto makanan berhasil diunggah")
);

// UPLOAD FOTO PROFIL
router.post("/profile-image", verifyToken, uploadFoodImage, (req, res) =>
  handleImageUpload(req, res, "profile_images", "Foto profil berhasil diunggah")
);

module.exports = router;
