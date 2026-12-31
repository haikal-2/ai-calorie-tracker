const { test, before, after } = require("node:test");
const assert = require("node:assert/strict");
const { db } = require("../config/firebase");

const {
  createAIResult,
  getAIResults,
  getAIResultById,
  updateAIResult,
  reportAIResult,
  deleteAIResult,
} = require("./ai-result.service");

const testUid = "test-ai-result-user";

const sampleAIResult = {
  imageUrl: "https://res.cloudinary.com/demo/image/upload/test-food.jpg",
  predictedFood: "Nasi Goreng",
  confidence: 0.95,
  servingSize: 250,
  calories: 400,
  protein: 12,
  carbs: 55,
  fat: 15,
  ingredients: ["Nasi (150 g)", "Telur (1 btr)"],
};

before(async () => {
  await db.collection("users").doc(testUid).set({
    name: "Test User",
  });
});

after(async () => {
  const snapshot = await db
    .collection("users")
    .doc(testUid)
    .collection("ai_results")
    .get();

  for (const doc of snapshot.docs) {
    await doc.ref.delete();
  }

  await db.collection("users").doc(testUid).delete();
});

test("Berhasil menyimpan hasil AI sesuai skema terpadu", async () => {
  const result = await createAIResult(testUid, sampleAIResult);

  assert.equal(result.predictedFood, "Nasi Goreng");
  assert.equal(result.finalFood, "Nasi Goreng");
  assert.equal(result.calories, 400);
  assert.equal(result.status, "success");
  assert.ok(result.resultId);
  assert.ok(result.createdAt);
  assert.ok(result.updatedAt);
});

test("Berhasil membaca seluruh hasil AI", async () => {
  await createAIResult(testUid, sampleAIResult);

  const results = await getAIResults(testUid);

  assert.ok(results.length > 0);
  assert.equal(results[0].predictedFood, "Nasi Goreng");
});

test("Berhasil membaca hasil AI berdasarkan ID", async () => {
  const created = await createAIResult(testUid, sampleAIResult);

  const result = await getAIResultById(testUid, created.resultId);

  assert.equal(result.resultId, created.resultId);
  assert.equal(result.finalFood, "Nasi Goreng");
});

test("Berhasil mengoreksi dan melaporkan hasil AI", async () => {
  const created = await createAIResult(testUid, sampleAIResult);

  const corrected = await updateAIResult(testUid, created.resultId, {
    correctedFood: "Nasi Goreng Kampung",
    finalFood: "Nasi Goreng Kampung",
    calories: 480,
  });
  assert.equal(corrected.finalFood, "Nasi Goreng Kampung");
  assert.equal(corrected.status, "corrected");

  const reported = await reportAIResult(
    testUid,
    created.resultId,
    "Estimasi kalori terlalu rendah"
  );
  assert.equal(reported.status, "reported");
  assert.equal(reported.reportReason, "Estimasi kalori terlalu rendah");
});

test("Berhasil menghapus hasil AI", async () => {
  const created = await createAIResult(testUid, sampleAIResult);

  const result = await deleteAIResult(testUid, created.resultId);

  assert.equal(result.success, true);
});

test("Menolak confidence yang tidak valid", async () => {
  await assert.rejects(
    createAIResult(testUid, {
      ...sampleAIResult,
      confidence: 1.5,
    }),
    /Confidence harus/
  );
});

test("Menolak kalori negatif", async () => {
  await assert.rejects(
    createAIResult(testUid, {
      ...sampleAIResult,
      calories: -100,
    }),
    /calories harus/
  );
});

test("Menolak imageUrl non-Cloudinary atau non-HTTPS", async () => {
  await assert.rejects(
    createAIResult(testUid, {
      ...sampleAIResult,
      imageUrl: "javascript:alert(1)",
    }),
    /URL HTTPS Cloudinary/
  );
  await assert.rejects(
    createAIResult(testUid, {
      ...sampleAIResult,
      imageUrl: "http://res.cloudinary.com/demo/image/upload/food.jpg",
    }),
    /URL HTTPS Cloudinary/
  );
  await assert.rejects(
    createAIResult(testUid, {
      ...sampleAIResult,
      imageUrl: "https://evil.example.com/food.jpg",
    }),
    /URL HTTPS Cloudinary/
  );
});
