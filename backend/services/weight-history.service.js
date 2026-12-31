const { db } = require("../config/firebase");

const weightHistoryCollection = (uid) => {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  return db.collection("users").doc(uid).collection("weight_history");
};

const ALLOWED_FIELDS = ["weightKg", "note", "recordedAt", "localDate", "timezoneId"];

function toIsoDate(date) {
  return date.toISOString().slice(0, 10);
}

function validateWeightData(data, isUpdate = false) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw new Error("Data berat badan tidak valid");
  }

  const fields = Object.keys(data);
  if (fields.length === 0) {
    throw new Error("Data perubahan tidak boleh kosong");
  }

  const invalidFields = fields.filter((field) => !ALLOWED_FIELDS.includes(field));
  if (invalidFields.length > 0) {
    throw new Error(`Field tidak diizinkan: ${invalidFields.join(", ")}`);
  }

  if (!isUpdate || data.weightKg !== undefined) {
    if (
      typeof data.weightKg !== "number" ||
      !Number.isFinite(data.weightKg) ||
      data.weightKg < 20 ||
      data.weightKg > 500
    ) {
      throw new Error("Berat badan harus berupa angka antara 20 dan 500 kg");
    }
  }

  if (
    data.note !== undefined &&
    data.note !== null &&
    (typeof data.note !== "string" || data.note.length > 200)
  ) {
    throw new Error("Catatan berat badan maksimal 200 karakter");
  }

  if (
    data.recordedAt !== undefined &&
    !(data.recordedAt instanceof Date) &&
    !(typeof data.recordedAt === "string" && !Number.isNaN(Date.parse(data.recordedAt)))
  ) {
    throw new Error("Waktu pengukuran tidak valid");
  }

  if (
    data.localDate !== undefined &&
    (typeof data.localDate !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(data.localDate))
  ) {
    throw new Error("Format localDate harus YYYY-MM-DD");
  }

  if (
    data.timezoneId !== undefined &&
    (typeof data.timezoneId !== "string" ||
      !/^(UTC|GMT|[A-Za-z_+-]+(\/[A-Za-z0-9_+.-]+)+)$/.test(data.timezoneId))
  ) {
    throw new Error("Format timezoneId tidak valid");
  }
}

// MEMBUAT CATATAN BERAT BADAN
async function createWeightHistory(uid, weightData) {
  validateWeightData(weightData, false);

  const now = new Date();
  const recordedAt = weightData.recordedAt ? new Date(weightData.recordedAt) : now;
  const docRef = weightHistoryCollection(uid).doc();

  const data = {
    weightKg: weightData.weightKg,
    note: weightData.note ?? null,
    recordedAt,
    localDate: weightData.localDate || toIsoDate(recordedAt),
    timezoneId: weightData.timezoneId || "Asia/Jakarta",
    createdAt: now,
    updatedAt: now,
  };

  await docRef.set(data);

  return {
    weightId: docRef.id,
    ...data,
  };
}

// MEMBACA RIWAYAT BERAT BADAN
async function getWeightHistory(uid) {
  const snapshot = await weightHistoryCollection(uid)
    .orderBy("recordedAt", "desc")
    .get();

  return snapshot.docs.map((doc) => ({
    weightId: doc.id,
    ...doc.data(),
  }));
}

// MEMPERBARUI CATATAN BERAT BADAN
async function updateWeightHistory(uid, weightId, updates) {
  if (!weightId) {
    throw new Error("Weight ID wajib diisi");
  }

  validateWeightData(updates, true);

  const docRef = weightHistoryCollection(uid).doc(weightId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    throw new Error("Catatan berat badan tidak ditemukan");
  }

  const data = {
    ...updates,
    updatedAt: new Date(),
  };

  if (data.recordedAt !== undefined) {
    data.recordedAt = new Date(data.recordedAt);
  }

  await docRef.update(data);

  const updatedSnapshot = await docRef.get();

  return {
    weightId: docRef.id,
    ...updatedSnapshot.data(),
  };
}

// MENGHAPUS CATATAN BERAT BADAN
async function deleteWeightHistory(uid, weightId) {
  if (!weightId) {
    throw new Error("Weight ID wajib diisi");
  }

  const docRef = weightHistoryCollection(uid).doc(weightId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    throw new Error("Catatan berat badan tidak ditemukan");
  }

  await docRef.delete();

  return {
    success: true,
    message: "Catatan berat badan berhasil dihapus",
  };
}

module.exports = {
  createWeightHistory,
  getWeightHistory,
  updateWeightHistory,
  deleteWeightHistory,
};
