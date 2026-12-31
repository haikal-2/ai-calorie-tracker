const { db } = require("../config/firebase");

const usersCollection = db.collection("users");

const ALLOWED_CREATE_FIELDS = [
  "name",
  "email",
  "dateOfBirth",
  "age",
  "gender",
  "heightCm",
  "weightKg",
  "initialWeightKg",
  "activityLevel",
  "goal",
  "targetWeightKg",
  "dailyWaterTargetMl",
  "photoUrl",
  "reminderEnabled",
];

const ALLOWED_UPDATE_FIELDS = [
  "name",
  "dateOfBirth",
  "age",
  "gender",
  "heightCm",
  "weightKg",
  "initialWeightKg",
  "activityLevel",
  "goal",
  "targetWeightKg",
  "dailyWaterTargetMl",
  "photoUrl",
  "reminderEnabled",
];

const REQUIRED_CREATE_FIELDS = [
  "name",
  "email",
  "age",
  "gender",
  "heightCm",
  "weightKg",
  "activityLevel",
  "goal",
  "targetWeightKg",
];

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

function assertNumberRange(value, field, min, max, integerOnly = false) {
  if (
    typeof value !== "number" ||
    !Number.isFinite(value) ||
    (integerOnly && !Number.isInteger(value)) ||
    value < min ||
    value > max
  ) {
    throw new Error(
      `${field} harus berupa ${integerOnly ? "bilangan bulat" : "angka"} antara ${min} dan ${max}`
    );
  }
}

function validateAndNormalizeProfileFields(data, isUpdate = false) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    throw new Error(isUpdate ? "Data perubahan tidak valid" : "Data profil tidak valid");
  }

  const fields = Object.keys(data);
  if (fields.length === 0) {
    throw new Error(
      isUpdate ? "Tidak ada data yang diperbarui" : "Data profil tidak boleh kosong"
    );
  }

  const allowed = isUpdate ? ALLOWED_UPDATE_FIELDS : ALLOWED_CREATE_FIELDS;
  const invalidFields = fields.filter((field) => !allowed.includes(field));
  if (invalidFields.length > 0) {
    throw new Error(`Field tidak diizinkan: ${invalidFields.join(", ")}`);
  }

  if (!isUpdate) {
    for (const reqField of REQUIRED_CREATE_FIELDS) {
      if (data[reqField] === undefined || data[reqField] === null) {
        throw new Error(`Field ${reqField} wajib diisi`);
      }
    }
  }

  const normalized = {};

  if (data.name !== undefined) {
    if (
      typeof data.name !== "string" ||
      !data.name.trim() ||
      data.name.trim().length > 100
    ) {
      throw new Error("name harus berupa teks 1–100 karakter");
    }
    normalized.name = data.name.trim();
  }

  if (data.email !== undefined) {
    if (
      typeof data.email !== "string" ||
      data.email.trim().length > 254 ||
      !EMAIL_REGEX.test(data.email.trim())
    ) {
      throw new Error("Format email tidak valid");
    }
    normalized.email = data.email.trim().toLowerCase();
  }

  if (data.dateOfBirth !== undefined) {
    if (data.dateOfBirth === null) {
      normalized.dateOfBirth = null;
    } else if (
      data.dateOfBirth instanceof Date &&
      !Number.isNaN(data.dateOfBirth.getTime())
    ) {
      normalized.dateOfBirth = data.dateOfBirth;
    } else if (
      data.dateOfBirth &&
      typeof data.dateOfBirth.toDate === "function"
    ) {
      normalized.dateOfBirth = data.dateOfBirth;
    } else if (
      typeof data.dateOfBirth === "string" &&
      !Number.isNaN(Date.parse(data.dateOfBirth))
    ) {
      normalized.dateOfBirth = new Date(data.dateOfBirth);
    } else {
      throw new Error("Format dateOfBirth tidak valid");
    }
  }

  if (data.age !== undefined) {
    assertNumberRange(data.age, "age", 10, 120, true);
    normalized.age = data.age;
  }

  if (data.gender !== undefined) {
    if (
      typeof data.gender !== "string" ||
      !data.gender.trim() ||
      data.gender.trim().length > 30
    ) {
      throw new Error("gender harus berupa teks 1–30 karakter");
    }
    normalized.gender = data.gender.trim();
  }

  if (data.heightCm !== undefined) {
    assertNumberRange(data.heightCm, "heightCm", 50, 250);
    normalized.heightCm = data.heightCm;
  }

  if (data.weightKg !== undefined) {
    assertNumberRange(data.weightKg, "weightKg", 20, 500);
    normalized.weightKg = data.weightKg;
  }

  if (data.initialWeightKg !== undefined) {
    assertNumberRange(data.initialWeightKg, "initialWeightKg", 20, 500);
    normalized.initialWeightKg = data.initialWeightKg;
  }

  if (data.targetWeightKg !== undefined) {
    assertNumberRange(data.targetWeightKg, "targetWeightKg", 20, 500);
    normalized.targetWeightKg = data.targetWeightKg;
  }

  if (data.activityLevel !== undefined) {
    if (
      typeof data.activityLevel !== "string" ||
      !data.activityLevel.trim() ||
      data.activityLevel.trim().length > 50
    ) {
      throw new Error("activityLevel harus berupa teks 1–50 karakter");
    }
    normalized.activityLevel = data.activityLevel.trim();
  }

  if (data.goal !== undefined) {
    if (
      typeof data.goal !== "string" ||
      !data.goal.trim() ||
      data.goal.trim().length > 60
    ) {
      throw new Error("goal harus berupa teks 1–60 karakter");
    }
    normalized.goal = data.goal.trim();
  }

  if (data.dailyWaterTargetMl !== undefined) {
    assertNumberRange(data.dailyWaterTargetMl, "dailyWaterTargetMl", 0, 10000);
    normalized.dailyWaterTargetMl = data.dailyWaterTargetMl;
  }

  if (data.photoUrl !== undefined) {
    if (data.photoUrl === null) {
      normalized.photoUrl = null;
    } else if (
      typeof data.photoUrl === "string" &&
      data.photoUrl.trim().length <= 2048 &&
      /^https:\/\/.+/.test(data.photoUrl.trim())
    ) {
      normalized.photoUrl = data.photoUrl.trim();
    } else {
      throw new Error("photoUrl harus berupa URL HTTPS valid atau null");
    }
  }

  if (data.reminderEnabled !== undefined) {
    if (typeof data.reminderEnabled !== "boolean") {
      throw new Error("reminderEnabled harus berupa boolean");
    }
    normalized.reminderEnabled = data.reminderEnabled;
  }

  return normalized;
}

// MEMBACA PROFIL
async function getUserProfile(uid) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  const snapshot = await usersCollection.doc(uid).get();

  if (!snapshot.exists) {
    return null;
  }

  return {
    uid: snapshot.id,
    ...snapshot.data(),
  };
}

// MEMBUAT PROFIL
async function createUserProfile(uid, profileData) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  const normalized = validateAndNormalizeProfileFields(profileData, false);

  const userRef = usersCollection.doc(uid);
  const existingUser = await userRef.get();

  if (existingUser.exists) {
    throw new Error("Profil pengguna sudah tersedia");
  }

  const now = new Date();

  const data = {
    uid,
    dateOfBirth: null,
    dailyWaterTargetMl: 2000,
    photoUrl: null,
    reminderEnabled: true,
    initialWeightKg: normalized.weightKg,
    ...normalized,
    createdAt: now,
    updatedAt: now,
  };

  await userRef.set(data);

  return data;
}

// MEMPERBARUI PROFIL
async function updateUserProfile(uid, updates) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  const normalized = validateAndNormalizeProfileFields(updates, true);

  const userRef = usersCollection.doc(uid);
  const snapshot = await userRef.get();

  if (!snapshot.exists) {
    throw new Error("Profil pengguna tidak ditemukan");
  }

  await userRef.update({
    ...normalized,
    updatedAt: new Date(),
  });

  return getUserProfile(uid);
}

module.exports = {
  getUserProfile,
  createUserProfile,
  updateUserProfile,
  validateAndNormalizeProfileFields,
};
