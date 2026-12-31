const { db } = require("../config/firebase");

const waterLogCollection = (uid) => {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  return db.collection("users").doc(uid).collection("water_logs");
};

const ALLOWED_FIELDS = ["amountMl", "label", "consumedAt", "localDate", "timezoneId"];

function toIsoDate(date) {
  return date.toISOString().slice(0, 10);
}

function validateWaterData(data, isUpdate = false) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw new Error("Data konsumsi air tidak valid");
  }

  const fields = Object.keys(data);
  if (fields.length === 0) {
    throw new Error("Data konsumsi air tidak boleh kosong");
  }

  const invalidFields = fields.filter((field) => !ALLOWED_FIELDS.includes(field));
  if (invalidFields.length > 0) {
    throw new Error(`Field tidak diizinkan: ${invalidFields.join(", ")}`);
  }

  if (!isUpdate || data.amountMl !== undefined) {
    if (
      typeof data.amountMl !== "number" ||
      !Number.isInteger(data.amountMl) ||
      data.amountMl <= 0 ||
      data.amountMl > 10000
    ) {
      throw new Error("Jumlah air harus bilangan bulat antara 1 dan 10000 ml");
    }
  }

  if (data.label !== undefined) {
    if (
      typeof data.label !== "string" ||
      !data.label.trim() ||
      data.label.trim().length > 60
    ) {
      throw new Error("Label konsumsi air harus teks 1–60 karakter");
    }
  }

  if (
    data.consumedAt !== undefined &&
    !(data.consumedAt instanceof Date) &&
    !(typeof data.consumedAt === "string" && !Number.isNaN(Date.parse(data.consumedAt)))
  ) {
    throw new Error("Waktu konsumsi air tidak valid");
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

// MEMBUAT CATATAN AIR
async function createWaterLog(uid, waterData) {
  validateWaterData(waterData, false);

  const now = new Date();
  const consumedAt = waterData.consumedAt ? new Date(waterData.consumedAt) : now;
  const docRef = waterLogCollection(uid).doc();

  const data = {
    amountMl: waterData.amountMl,
    label: (waterData.label || "Air Putih").trim(),
    consumedAt,
    localDate: waterData.localDate || toIsoDate(consumedAt),
    timezoneId: waterData.timezoneId || "Asia/Jakarta",
    createdAt: now,
    updatedAt: now,
  };

  await docRef.set(data);

  return {
    waterLogId: docRef.id,
    ...data,
  };
}

// MEMBACA CATATAN AIR
async function getWaterLogs(uid) {
  const snapshot = await waterLogCollection(uid)
    .orderBy("consumedAt", "desc")
    .get();

  return snapshot.docs.map((doc) => ({
    waterLogId: doc.id,
    ...doc.data(),
  }));
}

// MEMPERBARUI CATATAN AIR
async function updateWaterLog(uid, waterLogId, updates) {
  if (!waterLogId) {
    throw new Error("Water Log ID wajib diisi");
  }

  validateWaterData(updates, true);

  const docRef = waterLogCollection(uid).doc(waterLogId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    throw new Error("Catatan konsumsi air tidak ditemukan");
  }

  const data = {
    ...updates,
    updatedAt: new Date(),
  };

  if (data.label !== undefined) {
    data.label = data.label.trim();
  }
  if (data.consumedAt !== undefined) {
    data.consumedAt = new Date(data.consumedAt);
  }

  await docRef.update(data);

  const updatedSnapshot = await docRef.get();

  return {
    waterLogId: docRef.id,
    ...updatedSnapshot.data(),
  };
}

// MENGHAPUS CATATAN AIR
async function deleteWaterLog(uid, waterLogId) {
  if (!waterLogId) {
    throw new Error("Water Log ID wajib diisi");
  }

  const docRef = waterLogCollection(uid).doc(waterLogId);
  const snapshot = await docRef.get();

  if (!snapshot.exists) {
    throw new Error("Catatan konsumsi air tidak ditemukan");
  }

  await docRef.delete();

  return {
    success: true,
    message: "Catatan konsumsi air berhasil dihapus",
  };
}

module.exports = {
  createWaterLog,
  getWaterLogs,
  updateWaterLog,
  deleteWaterLog,
};
