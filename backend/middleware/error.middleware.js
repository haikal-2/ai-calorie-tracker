const logger = require("../utils/logger");

const NOT_FOUND_PATTERNS = ["tidak ditemukan"];

const CLIENT_VALIDATION_PATTERNS = [
  "wajib",
  "tidak valid",
  "tidak boleh kosong",
  "harus berupa",
  "harus antara",
  "harus bilangan",
  "harus menggunakan",
  "maksimal",
  "Field tidak diizinkan",
  "sudah tersedia",
  "sudah ada",
  "Tidak ada data yang diperbarui",
  "hanya boleh dibuat",
  "tidak boleh diperbarui",
  "tidak boleh lebih",
  "Format ",
];

function classifyErrorStatus(error) {
  if (!error) return 500;
  if (typeof error.statusCode === "number" && error.statusCode >= 400 && error.statusCode < 600) {
    return error.statusCode;
  }
  if (error.type === "entity.too.large") {
    return 413;
  }
  if (error.type === "entity.parse.failed" || error instanceof SyntaxError) {
    return 400;
  }

  const msg = typeof error.message === "string" ? error.message : "";
  if (NOT_FOUND_PATTERNS.some((p) => msg.includes(p))) {
    return 404;
  }
  if (CLIENT_VALIDATION_PATTERNS.some((p) => msg.includes(p))) {
    return 400;
  }

  return 500;
}

function errorHandler(err, req, res, next) {
  if (res.headersSent) {
    return next(err);
  }

  const status = classifyErrorStatus(err);

  if (status >= 500) {
    logger.error(
      {
        err: { name: err.name, code: err.code, message: err.message },
        method: req.method,
        path: req.originalUrl || req.url,
      },
      "Unhandled internal server error"
    );
    return res.status(500).json({
      success: false,
      message: "Terjadi kesalahan internal pada server",
    });
  }

  const safeMessage =
    status === 413
      ? "Ukuran payload terlalu besar"
      : err.type === "entity.parse.failed" || err instanceof SyntaxError
      ? "Format JSON tidak valid"
      : err.message || "Permintaan tidak valid";

  return res.status(status).json({
    success: false,
    message: safeMessage,
  });
}

module.exports = {
  errorHandler,
  classifyErrorStatus,
};
