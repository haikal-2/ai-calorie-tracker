const { db } = require("../config/firebase");

const aiResultCollection = (uid) => {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  return db.collection("users").doc(uid).collection("ai_results");
};

const ALLOWED_CREATE_FIELDS = [
  "imageUrl",
  "predictedFood",
  "correctedFood",
  "finalFood",
  "confidence",
  "servingSize",
  "calories",
  "protein",
  "carbs",
  "fat",
  "ingredients",
  "status",
  "foodLogId",
];

const ALLOWED_CORRECTION_FIELDS = [
  "correctedFood",
  "finalFood",
  "servingSize",
  "calories",
  "protein",
  "carbs",
  "fat",
  "foodLogId",
];

function validateNumberRange(value, field, min, max, strictMin = false) {
  if (
    typeof value !== "number" ||
    !Number.isFinite(value) ||
    (strictMin ? value <= min : value < min) ||
    value > max
  ) {
    throw new Error(
      `${field} harus berupa angka antara ${min} dan ${max}`
    );
  }
}

const CLOUDINARY_HTTPS_URL_REGEX =
  /^https:\/\/res\.cloudinary\.com\/[a-zA-Z0-9_-]+\/image\/upload\/.+$/;

function validateAIResult(data) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw new Error("Data hasil AI tidak valid");
  }

  const invalidFields = Object.keys(data).filter(
    (field) => !ALLOWED_CREATE_FIELDS.includes(field)
  );

  if (invalidFields.length > 0) {
    throw new Error(`Field tidak diizinkan: ${invalidFields.join(", ")}`);
  }

  const requiredFields = [
    "imageUrl",
    "predictedFood",
    "confidence",
    "calories",
    "protein",
    "carbs",
    "fat",
  ];

  for (const field of requiredFields) {
    if (data[field] === undefined) {
      throw new Error(`Field ${field} wajib diisi`);
    }
  }

  if (
    typeof data.imageUrl !== "string" ||
    !CLOUDINARY_HTTPS_URL_REGEX.test(data.imageUrl.trim())
  ) {
    throw new Error("imageUrl wajib berupa URL HTTPS Cloudinary yang valid");
  }

  if (typeof data.predictedFood !== "string" || !data.predictedFood.trim()) {
    throw new Error("predictedFood wajib diisi");
  }

  if (
    data.correctedFood !== undefined &&
    data.correctedFood !== null &&
    (typeof data.correctedFood !== "string" || !data.correctedFood.trim())
  ) {
    throw new Error("correctedFood harus berupa teks atau null");
  }

  if (
    data.finalFood !== undefined &&
    (typeof data.finalFood !== "string" || !data.finalFood.trim())
  ) {
    throw new Error("finalFood wajib berupa teks tidak kosong");
  }

  if (
    typeof data.confidence !== "number" ||
    !Number.isFinite(data.confidence) ||
    data.confidence < 0 ||
    data.confidence > 1
  ) {
    throw new Error("Confidence harus berupa angka antara 0 dan 1");
  }

  const servingSize = data.servingSize ?? 100;
  validateNumberRange(servingSize, "servingSize", 0, 10000, true);
  validateNumberRange(data.calories, "calories", 0, 1000000);
  validateNumberRange(data.protein, "protein", 0, 1000000);
  validateNumberRange(data.carbs, "carbs", 0, 1000000);
  validateNumberRange(data.fat, "fat", 0, 1000000);

  if (data.ingredients !== undefined) {
    if (
      !Array.isArray(data.ingredients) ||
      data.ingredients.length > 30 ||
      data.ingredients.some((i) => typeof i !== "string" || !i.trim())
    ) {
      throw new Error("ingredients harus berupa array teks (maksimal 30 item)");
    }
  }

  if (
    data.status !== undefined &&
    !["success", "corrected", "reported"].includes(data.status)
  ) {
    throw new Error("status tidak valid");
  }

  if (
    data.foodLogId !== undefined &&
    data.foodLogId !== null &&
    (typeof data.foodLogId !== "string" || !data.foodLogId.trim())
  ) {
    throw new Error("foodLogId harus berupa string atau null");
  }
}

// MENYIMPAN HASIL AI
async function createAIResult(uid, resultData) {
  validateAIResult(resultData);

  const now = new Date();
  const docRef = aiResultCollection(uid).doc();

  const data = {
    imageUrl: resultData.imageUrl.trim(),
    predictedFood: resultData.predictedFood.trim(),
    correctedFood: resultData.correctedFood ?? null,
    finalFood: (resultData.finalFood || resultData.predictedFood).trim(),
    confidence: resultData.confidence,
    servingSize: resultData.servingSize ?? 100,
    calories: resultData.calories,
    protein: resultData.protein,
    carbs: resultData.carbs,
    fat: resultData.fat,
    ingredients: resultData.ingredients ?? [],
    status: resultData.status ?? "success",
    reportReason: null,
    foodLogId: resultData.foodLogId ?? null,
    createdAt: now,
    updatedAt: now,
  };

  await docRef.set(data);

  return {
    resultId: docRef.id,
    ...data,
  };
}

// MEMBACA SELURUH HASIL AI
async function getAIResults(uid) {
  const snapshot = await aiResultCollection(uid)
    .orderBy("createdAt", "desc")
    .get();

  return snapshot.docs.map((doc) => ({
    resultId: doc.id,
    ...doc.data(),
  }));
}

// MEMBACA SATU HASIL AI
async function getAIResultById(uid, resultId) {
  if (!resultId) {
    throw new Error("Result ID wajib diisi");
  }

  const docRef = aiResultCollection(uid).doc(resultId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    return null;
  }

  return {
    resultId: snapshot.id,
    ...snapshot.data(),
  };
}

// KOREKSI HASIL AI OLEH PENGGUNA
async function updateAIResult(uid, resultId, updates) {
  if (!resultId) {
    throw new Error("Result ID wajib diisi");
  }

  if (!updates || typeof updates !== "object" || Array.isArray(updates)) {
    throw new Error("Data perubahan tidak valid");
  }

  const fields = Object.keys(updates);
  if (fields.length === 0) {
    throw new Error("Tidak ada data yang diperbarui");
  }

  const invalidFields = fields.filter(
    (field) => !ALLOWED_CORRECTION_FIELDS.includes(field)
  );
  if (invalidFields.length > 0) {
    throw new Error(`Field tidak diizinkan: ${invalidFields.join(", ")}`);
  }

  const docRef = aiResultCollection(uid).doc(resultId);
  const snapshot = await docRef.get();
  if (!snapshot.exists) {
    throw new Error("Hasil AI tidak ditemukan");
  }

  const patch = {};
  if (updates.correctedFood !== undefined) {
    if (
      updates.correctedFood !== null &&
      (typeof updates.correctedFood !== "string" || !updates.correctedFood.trim())
    ) {
      throw new Error("correctedFood harus berupa teks atau null");
    }
    patch.correctedFood = updates.correctedFood
      ? updates.correctedFood.trim()
      : null;
  }
  if (updates.finalFood !== undefined) {
    if (typeof updates.finalFood !== "string" || !updates.finalFood.trim()) {
      throw new Error("finalFood wajib berupa teks tidak kosong");
    }
    patch.finalFood = updates.finalFood.trim();
  }
  if (updates.servingSize !== undefined) {
    validateNumberRange(updates.servingSize, "servingSize", 0, 10000, true);
    patch.servingSize = updates.servingSize;
  }
  for (const numField of ["calories", "protein", "carbs", "fat"]) {
    if (updates[numField] !== undefined) {
      validateNumberRange(updates[numField], numField, 0, 1000000);
      patch[numField] = updates[numField];
    }
  }
  if (updates.foodLogId !== undefined) {
    if (
      updates.foodLogId !== null &&
      (typeof updates.foodLogId !== "string" || !updates.foodLogId.trim())
    ) {
      throw new Error("foodLogId harus berupa string atau null");
    }
    patch.foodLogId = updates.foodLogId;
  }

  patch.status = "corrected";
  patch.updatedAt = new Date();

  await docRef.update(patch);
  const updated = await docRef.get();

  return {
    resultId: updated.id,
    ...updated.data(),
  };
}

// MELAPORKAN HASIL AI BERMASALAH / TIDAK AKURAT
async function reportAIResult(uid, resultId, reason) {
  if (!resultId) {
    throw new Error("Result ID wajib diisi");
  }
  if (typeof reason !== "string" || !reason.trim() || reason.trim().length > 500) {
    throw new Error("Alasan laporan wajib diisi (maksimal 500 karakter)");
  }

  const docRef = aiResultCollection(uid).doc(resultId);
  const snapshot = await docRef.get();
  if (!snapshot.exists) {
    throw new Error("Hasil AI tidak ditemukan");
  }

  await docRef.update({
    status: "reported",
    reportReason: reason.trim(),
    updatedAt: new Date(),
  });

  const updated = await docRef.get();
  return {
    resultId: updated.id,
    ...updated.data(),
  };
}

// MENGHAPUS HASIL AI
async function deleteAIResult(uid, resultId) {
  if (!resultId) {
    throw new Error("Result ID wajib diisi");
  }

  const docRef = aiResultCollection(uid).doc(resultId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    throw new Error("Hasil AI tidak ditemukan");
  }

  await docRef.delete();

  return {
    success: true,
    message: "Hasil AI berhasil dihapus",
  };
}

module.exports = {
  createAIResult,
  getAIResults,
  getAIResultById,
  updateAIResult,
  reportAIResult,
  deleteAIResult,
};
