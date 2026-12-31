const { test } = require("node:test");
const assert = require("node:assert/strict");
const {
  analyzeFoodImageFromUrl,
  normalizeVisionResponse,
  assertCloudinaryUrl,
} = require("./gemini-ai.service");

test("assertCloudinaryUrl menolak URL non-Cloudinary untuk mencegah SSRF", () => {
  assert.throws(
    () => assertCloudinaryUrl("http://169.254.169.254/latest/meta-data/"),
    /URL HTTPS Cloudinary/
  );
  assert.throws(
    () => assertCloudinaryUrl("https://evil.example.com/food.jpg"),
    /URL HTTPS Cloudinary/
  );
  assert.doesNotThrow(() =>
    assertCloudinaryUrl("https://res.cloudinary.com/demo/image/upload/v1/food.jpg")
  );
});

test("analyzeFoodImageFromUrl mengembalikan error 503 bila GEMINI_API_KEY tidak diatur (tanpa mock palsu)", async () => {
  const prevKey = process.env.GEMINI_API_KEY;
  delete process.env.GEMINI_API_KEY;
  try {
    await assert.rejects(
      analyzeFoodImageFromUrl(
        "https://res.cloudinary.com/demo/image/upload/v1/food.jpg"
      ),
      (err) => err.statusCode === 503 && /GEMINI_API_KEY/.test(err.message)
    );
  } finally {
    if (prevKey !== undefined) process.env.GEMINI_API_KEY = prevKey;
  }
});

test("normalizeVisionResponse membatasi nilai dan membersihkan output AI", () => {
  const normalized = normalizeVisionResponse({
    predictedFood: "  Soto Ayam Lamongan  ",
    portionLabel: "1 mangkuk (300 g)",
    servingSize: 300,
    confidence: 1.4,
    calories: -10,
    protein: 22.6,
    carbs: 35.2,
    fat: 9.8,
    ingredients: ["Ayam suwir", "", "Bihun"],
  });

  assert.equal(normalized.predictedFood, "Soto Ayam Lamongan");
  assert.equal(normalized.confidence, 1);
  assert.equal(normalized.calories, 0);
  assert.equal(normalized.protein, 23);
  assert.deepEqual(normalized.ingredients, ["Ayam suwir", "Bihun"]);
});
