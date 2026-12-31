const express = require("express");
const router = express.Router();
const { verifyToken } = require("../middleware/auth.middleware");
const { deleteUserAccount } = require("../services/account.service");

// HAPUS AKUN DAN SELURUH DATA PENGGUNA SECARA PERMANEN (Google Play Account Deletion Policy)
router.delete("/", verifyToken, async (req, res, next) => {
  try {
    const result = await deleteUserAccount(req.user.uid);
    return res.status(200).json(result);
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
