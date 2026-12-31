const { db } = require("../config/firebase");

const usersCollection = db.collection("users");

const ALLOWED_FIELDS = [
  "totalCalories",
  "totalProtein",
  "totalCarbs",
  "totalFat",
];

function validateDate(date) {
  if (typeof date !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(date)) {
    throw new Error("Tanggal harus menggunakan format YYYY-MM-DD");
  }

  const parsedDate = new Date(`${date}T00:00:00.000Z`);

  if (
    Number.isNaN(parsedDate.getTime()) ||
    parsedDate.toISOString().slice(0, 10) !== date
  ) {
    throw new Error("Tanggal tidak valid");
  }
}

function validateSummaryData(data) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw new Error("Data ringkasan harus berupa object");
  }

  const fields = Object.keys(data);

  if (fields.length === 0) {
    throw new Error("Data ringkasan tidak boleh kosong");
  }

  for (const field of fields) {
    if (!ALLOWED_FIELDS.includes(field)) {
      throw new Error(`Field ${field} tidak diizinkan`);
    }

    if (
      typeof data[field] !== "number" ||
      !Number.isFinite(data[field]) ||
      data[field] < 0
    ) {
      throw new Error(`${field} harus berupa angka minimal 0`);
    }
  }

  for (const field of ALLOWED_FIELDS) {
    if (data[field] === undefined) {
      throw new Error(`Field ${field} wajib diisi`);
    }
  }
}

// Membaca ringkasan harian
async function getDailySummary(uid, date) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  validateDate(date);

  const snapshot = await usersCollection
    .doc(uid)
    .collection("daily_summaries")
    .doc(date)
    .get();

  if (!snapshot.exists) {
    return null;
  }

  return {
    date: snapshot.id,
    ...snapshot.data(),
  };
}

// Membuat atau memperbarui ringkasan harian (hanya untuk pemanggilan internal server)
async function saveDailySummary(uid, date, summaryData) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  validateDate(date);
  validateSummaryData(summaryData);

  const summaryRef = usersCollection
    .doc(uid)
    .collection("daily_summaries")
    .doc(date);

  const now = new Date();

  const summary = {
    date,
    totalCalories: summaryData.totalCalories,
    totalProtein: summaryData.totalProtein,
    totalCarbs: summaryData.totalCarbs,
    totalFat: summaryData.totalFat,
    updatedAt: now,
  };

  await summaryRef.set(summary);

  return summary;
}

// Menghitung ulang ringkasan harian secara otomatis dari food_logs (authoritative server-side)
async function recalculateDailySummary(uid, date) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  validateDate(date);

  const snapshot = await usersCollection
    .doc(uid)
    .collection("food_logs")
    .where("localDate", "==", date)
    .get();

  let totalCalories = 0;
  let totalProtein = 0;
  let totalCarbs = 0;
  let totalFat = 0;

  for (const doc of snapshot.docs) {
    const item = doc.data();
    totalCalories += Number(item.calories) || 0;
    totalProtein += Number(item.protein) || 0;
    totalCarbs += Number(item.carbs) || 0;
    totalFat += Number(item.fat) || 0;
  }

  return saveDailySummary(uid, date, {
    totalCalories: Math.round(totalCalories * 100) / 100,
    totalProtein: Math.round(totalProtein * 100) / 100,
    totalCarbs: Math.round(totalCarbs * 100) / 100,
    totalFat: Math.round(totalFat * 100) / 100,
  });
}

// Membaca riwayat ringkasan harian (maksimal 31 hari terakhir)
async function getDailySummaryHistory(uid, days = 7) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }
  const safeDays = Math.min(Math.max(parseInt(days, 10) || 7, 1), 31);
  const snapshot = await usersCollection
    .doc(uid)
    .collection("daily_summaries")
    .orderBy("date", "desc")
    .limit(safeDays)
    .get();

  return snapshot.docs.map((doc) => ({
    date: doc.id,
    ...doc.data(),
  }));
}

module.exports = {
  getDailySummary,
  saveDailySummary,
  recalculateDailySummary,
  getDailySummaryHistory,
};
