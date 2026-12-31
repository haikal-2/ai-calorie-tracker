const { describe, it, before, after } = require("node:test");
const assert = require("node:assert/strict");

process.env.FIRESTORE_EMULATOR_HOST = "127.0.0.1:8080";

const { db } = require("../config/firebase");
const {
  getUserProfile,
  createUserProfile,
  updateUserProfile,
} = require("./user.service");

const TEST_UID = "test-user-profile-service";

const VALID_PROFILE = {
  name: "Pengguna Tes",
  email: "test@example.com",
  age: 26,
  gender: "Wanita",
  heightCm: 162,
  weightKg: 62,
  activityLevel: "Cukup Aktif",
  goal: "Menurunkan Berat Badan",
  targetWeightKg: 56,
  dailyWaterTargetMl: 2000,
};

describe("User Profile Service (Strict Validation F-11)", () => {
  before(async () => {
    await db.collection("users").doc(TEST_UID).delete();
  });

  after(async () => {
    await db.collection("users").doc(TEST_UID).delete();
  });

  it("Menolak pembuatan profil jika field wajib hilang", async () => {
    await assert.rejects(
      createUserProfile(TEST_UID, { name: "Tidak Lengkap", email: "a@b.com" }),
      /wajib diisi/
    );
  });

  it("Menolak nilai usia, tinggi, berat, dan photoUrl yang tidak valid", async () => {
    await assert.rejects(
      createUserProfile(TEST_UID, { ...VALID_PROFILE, age: -5 }),
      /age harus/
    );
    await assert.rejects(
      createUserProfile(TEST_UID, { ...VALID_PROFILE, weightKg: "hack" }),
      /weightKg harus/
    );
    await assert.rejects(
      createUserProfile(TEST_UID, { ...VALID_PROFILE, heightCm: 999 }),
      /heightCm harus/
    );
    await assert.rejects(
      createUserProfile(TEST_UID, {
        ...VALID_PROFILE,
        photoUrl: "http://insecure.example.com/a.jpg",
      }),
      /photoUrl harus/
    );
  });

  it("Berhasil membuat profil pengguna dengan payload valid", async () => {
    const profile = await createUserProfile(TEST_UID, VALID_PROFILE);

    assert.equal(profile.uid, TEST_UID);
    assert.equal(profile.name, "Pengguna Tes");
    assert.equal(profile.initialWeightKg, 62);
    assert.equal(profile.reminderEnabled, true);
    assert.equal(profile.photoUrl, null);
    assert.ok(profile.createdAt);
    assert.ok(profile.updatedAt);
  });

  it("Berhasil membaca profil pengguna", async () => {
    const profile = await getUserProfile(TEST_UID);

    assert.equal(profile.uid, TEST_UID);
    assert.equal(profile.name, "Pengguna Tes");
  });

  it("Berhasil memperbarui profil pengguna dengan payload valid", async () => {
    const profile = await updateUserProfile(TEST_UID, {
      name: "Nama Baru",
      weightKg: 60.5,
      reminderEnabled: false,
      photoUrl: "https://res.cloudinary.com/demo/image/upload/avatar.jpg",
    });

    assert.equal(profile.name, "Nama Baru");
    assert.equal(profile.weightKg, 60.5);
    assert.equal(profile.reminderEnabled, false);
  });

  it("Menolak update dengan tipe data atau field terlarang", async () => {
    await assert.rejects(
      updateUserProfile(TEST_UID, { age: 999 }),
      /age harus/
    );
    await assert.rejects(
      updateUserProfile(TEST_UID, { uid: "other-uid" }),
      /Field tidak diizinkan/
    );
  });

  it("Menolak pembuatan profil duplikat", async () => {
    await assert.rejects(
      createUserProfile(TEST_UID, VALID_PROFILE),
      /Profil pengguna sudah tersedia/
    );
  });

  it("Mengembalikan null jika profil tidak ditemukan", async () => {
    const profile = await getUserProfile("user-tidak-ada");
    assert.equal(profile, null);
  });
});
