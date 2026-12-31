const { test } = require("node:test");
const assert = require("node:assert/strict");
const { db } = require("../config/firebase");
const {
  deleteUserAccount,
  USER_SUBCOLLECTIONS,
} = require("./account.service");

test("deleteUserAccount menghapus dokumen profil dan seluruh 8 subkoleksi pengguna", async () => {
  const uid = "test-delete-account-user";
  const userRef = db.collection("users").doc(uid);

  await userRef.set({ uid, name: "Hapus Saya", email: "hapus@example.com" });
  for (const sub of USER_SUBCOLLECTIONS) {
    await userRef.collection(sub).doc("doc1").set({ sample: true });
    await userRef.collection(sub).doc("doc2").set({ sample: true });
  }

  const result = await deleteUserAccount(uid, { skipAuthDelete: true });
  assert.equal(result.success, true);

  const userSnap = await userRef.get();
  assert.equal(userSnap.exists, false);

  for (const sub of USER_SUBCOLLECTIONS) {
    assert.equal(result.deletedCounts[sub], 2);
    const snap = await userRef.collection(sub).get();
    assert.equal(snap.empty, true);
  }
});

test("deleteUserAccount menolak UID kosong", async () => {
  await assert.rejects(
    deleteUserAccount("", { skipAuthDelete: true }),
    /UID pengguna wajib diisi/
  );
});
