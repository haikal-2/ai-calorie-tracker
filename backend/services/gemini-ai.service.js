const { GoogleGenAI, Type } = require("@google/genai");
const { detectImageMagicBytes } = require("../middleware/upload.middleware");

const CLOUDINARY_HTTPS_URL_REGEX =
  /^https:\/\/res\.cloudinary\.com\/[a-zA-Z0-9_-]+\/image\/upload\/.+$/;

const MAX_IMAGE_BYTES = 5 * 1024 * 1024;
const ALLOWED_MEAL_TYPES = ["Sarapan", "Makan Siang", "Makan Malam", "Camilan"];

function getGeminiClient() {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey || !apiKey.trim()) {
    throw Object.assign(
      new Error(
        "Layanan AI belum dikonfigurasi pada server (GEMINI_API_KEY belum diatur)"
      ),
      { statusCode: 503 }
    );
  }
  return new GoogleGenAI({ apiKey: apiKey.trim() });
}

function getModelName() {
  return (process.env.GEMINI_MODEL || "gemini-3.5-flash-lite").trim();
}

function assertCloudinaryUrl(imageUrl) {
  if (
    typeof imageUrl !== "string" ||
    !CLOUDINARY_HTTPS_URL_REGEX.test(imageUrl.trim())
  ) {
    throw Object.assign(
      new Error("imageUrl wajib berupa URL HTTPS Cloudinary yang valid"),
      { statusCode: 400 }
    );
  }
}

async function fetchValidatedImage(imageUrl) {
  assertCloudinaryUrl(imageUrl);

  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 15000);
  try {
    const response = await fetch(imageUrl.trim(), {
      signal: controller.signal,
    });
    if (!response.ok) {
      throw Object.assign(
        new Error("Gagal mengambil foto makanan dari penyimpanan"),
        { statusCode: 502 }
      );
    }

    const arrayBuffer = await response.arrayBuffer();
    const buffer = Buffer.from(arrayBuffer);
    if (buffer.length === 0 || buffer.length > MAX_IMAGE_BYTES) {
      throw Object.assign(new Error("Ukuran foto makanan tidak valid"), {
        statusCode: 400,
      });
    }

    const mimeType = detectImageMagicBytes(buffer);
    if (!mimeType) {
      throw Object.assign(
        new Error("Konten gambar bukan JPEG, PNG, atau WebP valid"),
        { statusCode: 400 }
      );
    }

    return { buffer, mimeType };
  } finally {
    clearTimeout(timeout);
  }
}

function normalizeVisionResponse(raw) {
  const predictedFood =
    typeof raw.predictedFood === "string" && raw.predictedFood.trim()
      ? raw.predictedFood.trim()
      : "Makanan Tidak Dikenali";
  const confidence = Math.min(
    1,
    Math.max(0, Number.isFinite(Number(raw.confidence)) ? Number(raw.confidence) : 0.5)
  );
  const servingSize = Math.min(
    10000,
    Math.max(1, Number.isFinite(Number(raw.servingSize)) ? Number(raw.servingSize) : 150)
  );
  const clampNum = (v) =>
    Math.min(1000000, Math.max(0, Number.isFinite(Number(v)) ? Math.round(Number(v)) : 0));

  const ingredients = Array.isArray(raw.ingredients)
    ? raw.ingredients
        .filter((x) => typeof x === "string" && x.trim())
        .map((x) => x.trim())
        .slice(0, 15)
    : [];

  return {
    predictedFood,
    portionLabel:
      typeof raw.portionLabel === "string" && raw.portionLabel.trim()
        ? raw.portionLabel.trim()
        : `1 Porsi (${servingSize} g)`,
    servingSize,
    confidence: Math.round(confidence * 100) / 100,
    calories: clampNum(raw.calories),
    protein: clampNum(raw.protein),
    carbs: clampNum(raw.carbs),
    fat: clampNum(raw.fat),
    ingredients,
  };
}

async function analyzeFoodImageFromUrl(imageUrl) {
  assertCloudinaryUrl(imageUrl);
  const ai = getGeminiClient();
  const { buffer, mimeType } = await fetchValidatedImage(imageUrl);

  const response = await ai.models.generateContent({
    model: getModelName(),
    contents: [
      {
        inlineData: {
          mimeType,
          data: buffer.toString("base64"),
        },
      },
      "Kamu adalah ahli gizi Indonesia. Identifikasi makanan/minuman dalam foto ini dalam bahasa Indonesia. Berikan estimasi realistis ukuran porsi (gram), kalori (kcal), protein (g), karbohidrat (g), lemak (g), tingkat keyakinan (0-1), dan daftar komponen bahan utama. Jika foto bukan makanan, isi predictedFood dengan 'Bukan Makanan', confidence <= 0.2, dan semua nutrisi 0.",
    ],
    config: {
      responseMimeType: "application/json",
      responseJsonSchema: {
        type: Type.OBJECT,
        properties: {
          predictedFood: { type: Type.STRING },
          portionLabel: { type: Type.STRING },
          servingSize: { type: Type.NUMBER },
          confidence: { type: Type.NUMBER },
          calories: { type: Type.NUMBER },
          protein: { type: Type.NUMBER },
          carbs: { type: Type.NUMBER },
          fat: { type: Type.NUMBER },
          ingredients: {
            type: Type.ARRAY,
            items: { type: Type.STRING },
          },
        },
        required: [
          "predictedFood",
          "portionLabel",
          "servingSize",
          "confidence",
          "calories",
          "protein",
          "carbs",
          "fat",
          "ingredients",
        ],
      },
    },
  });

  const parsed = JSON.parse(response.text || "{}");
  return normalizeVisionResponse(parsed);
}

async function generatePersonalizedRecommendations({
  profile,
  remainingCalories,
  todayFoods = [],
}) {
  const ai = getGeminiClient();
  const eatenSummary = todayFoods.length
    ? todayFoods.map((f) => `${f.foodName} (${f.calories} kcal)`).join(", ")
    : "Belum ada catatan makanan hari ini";

  const prompt = `Kamu adalah ahli gizi Indonesia. Berikan 4 rekomendasi makanan Indonesia yang sehat, mudah ditemukan, dan sesuai dengan profil pengguna:
- Tujuan: ${profile.goal}
- Target kalori harian: ${profile.calorieTarget || 1800} kcal
- Sisa kalori hari ini: ${remainingCalories} kcal
- Berat saat ini: ${profile.weightKg} kg, target: ${profile.targetWeightKg} kg
- Sudah dimakan hari ini: ${eatenSummary}

Pastikan kalori tiap rekomendasi masuk akal (tidak melebihi sisa kalori bila memungkinkan) dan berikan alasan personal singkat dalam bahasa Indonesia.`;

  const response = await ai.models.generateContent({
    model: getModelName(),
    contents: prompt,
    config: {
      responseMimeType: "application/json",
      responseJsonSchema: {
        type: Type.ARRAY,
        items: {
          type: Type.OBJECT,
          properties: {
            foodName: { type: Type.STRING },
            description: { type: Type.STRING },
            calories: { type: Type.NUMBER },
            protein: { type: Type.NUMBER },
            carbs: { type: Type.NUMBER },
            fat: { type: Type.NUMBER },
            reason: { type: Type.STRING },
          },
          required: [
            "foodName",
            "description",
            "calories",
            "protein",
            "carbs",
            "fat",
            "reason",
          ],
        },
      },
    },
  });

  const list = JSON.parse(response.text || "[]");
  if (!Array.isArray(list) || list.length === 0) {
    throw Object.assign(new Error("AI gagal menghasilkan rekomendasi"), {
      statusCode: 502,
    });
  }

  return list.slice(0, 6).map((item) => ({
    foodName: String(item.foodName || "").trim() || "Menu Sehat",
    description: String(item.description || "").trim() || "Pilihan seimbang",
    calories: Math.max(0, Math.round(Number(item.calories) || 0)),
    protein: Math.max(0, Math.round(Number(item.protein) || 0)),
    carbs: Math.max(0, Math.round(Number(item.carbs) || 0)),
    fat: Math.max(0, Math.round(Number(item.fat) || 0)),
    reason: String(item.reason || "").trim() || "Sesuai target harian Anda",
  }));
}

async function generateDailyMealPlan({ profile, date, targetCalories }) {
  const ai = getGeminiClient();

  const prompt = `Kamu adalah ahli gizi Indonesia. Buat rencana menu harian (4 waktu makan: Sarapan, Makan Siang, Makan Malam, Camilan) untuk tanggal ${date} menggunakan masakan Indonesia sehari-hari:
- Tujuan: ${profile.goal}
- Target kalori harian: ${targetCalories} kcal
- Berat badan: ${profile.weightKg} kg -> target ${profile.targetWeightKg} kg
- Tingkat aktivitas: ${profile.activityLevel}

Total kalori keempat menu harus mendekati ${targetCalories} kcal (selisih maksimal ±10%).`;

  const response = await ai.models.generateContent({
    model: getModelName(),
    contents: prompt,
    config: {
      responseMimeType: "application/json",
      responseJsonSchema: {
        type: Type.OBJECT,
        properties: {
          meals: {
            type: Type.ARRAY,
            items: {
              type: Type.OBJECT,
              properties: {
                mealType: { type: Type.STRING },
                foodName: { type: Type.STRING },
                portion: { type: Type.STRING },
                calories: { type: Type.NUMBER },
                protein: { type: Type.NUMBER },
                carbs: { type: Type.NUMBER },
                fat: { type: Type.NUMBER },
              },
              required: [
                "mealType",
                "foodName",
                "portion",
                "calories",
                "protein",
                "carbs",
                "fat",
              ],
            },
          },
        },
        required: ["meals"],
      },
    },
  });

  const parsed = JSON.parse(response.text || "{}");
  const rawMeals = Array.isArray(parsed.meals) ? parsed.meals : [];
  const meals = rawMeals.slice(0, 8).map((m, idx) => ({
    mealType: ALLOWED_MEAL_TYPES.includes(m.mealType)
      ? m.mealType
      : ALLOWED_MEAL_TYPES[idx % ALLOWED_MEAL_TYPES.length],
    foodName: String(m.foodName || "").trim() || "Menu Sehat",
    portion: String(m.portion || "1 porsi").trim(),
    calories: Math.max(0, Math.round(Number(m.calories) || 0)),
    protein: Math.max(0, Math.round(Number(m.protein) || 0)),
    carbs: Math.max(0, Math.round(Number(m.carbs) || 0)),
    fat: Math.max(0, Math.round(Number(m.fat) || 0)),
  }));

  if (meals.length === 0) {
    throw Object.assign(new Error("AI gagal menyusun meal plan"), {
      statusCode: 502,
    });
  }

  const totalCalories = meals.reduce((sum, item) => sum + item.calories, 0);
  return { date, meals, totalCalories };
}

module.exports = {
  analyzeFoodImageFromUrl,
  generatePersonalizedRecommendations,
  generateDailyMealPlan,
  normalizeVisionResponse,
  assertCloudinaryUrl,
};
