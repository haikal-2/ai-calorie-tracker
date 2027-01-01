// LOAD ENVIRONMENT VARIABLES
require("dotenv").config();

const express = require("express");
const helmet = require("helmet");
const cors = require("cors");
const rateLimit = require("express-rate-limit");

const { verifyToken } = require("./middleware/auth.middleware");
const { errorHandler } = require("./middleware/error.middleware");
const {
  isFirebaseReady,
  getFirebaseInitError,
} = require("./config/firebase");
const logger = require("./utils/logger");

const userRoutes = require("./routes/user.routes");
const accountRoutes = require("./routes/account.routes");
const dailyTargetRoutes = require("./routes/daily-target.routes");
const dailySummaryRoutes = require("./routes/daily-summary.routes");
const foodLogRoutes = require("./routes/food-log.routes");
const weightHistoryRoutes = require("./routes/weight-history.routes");
const waterLogRoutes = require("./routes/water-log.routes");
const mealPlanRoutes = require("./routes/meal-plan.routes");
const aiResultRoutes = require("./routes/ai-result.routes");
const recommendationRoutes = require("./routes/recommendation.routes");
const uploadRoutes = require("./routes/upload.routes");
const legalRoutes = require("./routes/legal.routes");

const app = express();
const PORT = Number(process.env.PORT) || 3000;

app.set("trust proxy", 1);

// SECURITY HEADERS
app.use(helmet());

// CORS (mobile native clients send no Origin; web origins must be explicitly allowed)
const allowedOrigins = (process.env.ALLOWED_ORIGINS || "")
  .split(",")
  .map((o) => o.trim())
  .filter(Boolean);

app.use(
  cors({
    origin(origin, callback) {
      if (!origin || allowedOrigins.includes(origin)) {
        return callback(null, true);
      }
      return callback(
        Object.assign(new Error("Origin tidak diizinkan oleh kebijakan CORS"), {
          statusCode: 403,
        })
      );
    },
    methods: ["GET", "POST", "PATCH", "DELETE", "OPTIONS"],
    allowedHeaders: ["Content-Type", "Authorization"],
  })
);

// PAYLOAD LIMIT
app.use(express.json({ limit: "100kb" }));

// RATE LIMITING
const generalLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 120,
  standardHeaders: true,
  legacyHeaders: false,
  message: {
    success: false,
    message: "Terlalu banyak permintaan, silakan coba lagi beberapa saat lagi",
  },
});

const heavyEndpointLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 25,
  standardHeaders: true,
  legacyHeaders: false,
  message: {
    success: false,
    message: "Batas unggah/analisis AI tercapai, silakan coba lagi nanti",
  },
});

app.use("/api", generalLimiter);

// HEALTH CHECK (for Cloud Run / Render / Koyeb / Vercel)
app.get("/health", (req, res) => {
  const firebaseReady = isFirebaseReady();
  res.status(200).json({
    success: true,
    status: firebaseReady ? "ok" : "degraded",
    firebaseReady,
    firebaseIssue: firebaseReady ? null : getFirebaseInitError(),
    geminiConfigured: Boolean((process.env.GEMINI_API_KEY || "").trim()),
    cloudinaryConfigured: Boolean(
      process.env.CLOUDINARY_CLOUD_NAME &&
        process.env.CLOUDINARY_API_KEY &&
        process.env.CLOUDINARY_API_SECRET
    ),
    timestamp: new Date().toISOString(),
  });
});

// PUBLIC LEGAL & ACCOUNT DELETION WEB PAGES
app.use("/", legalRoutes);

// ROOT
app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "AI Calorie Tracker Backend API aktif",
  });
});

// Guard /api/* cleanly if Firebase Admin credentials are missing/malformed
app.use("/api", (req, res, next) => {
  if (!isFirebaseReady()) {
    return res.status(503).json({
      success: false,
      message:
        getFirebaseInitError() ||
        "Layanan Firebase Admin belum siap pada server.",
    });
  }
  next();
});

// AUTH VERIFICATION
app.get("/api/auth/verify", verifyToken, (req, res) => {
  res.json({
    success: true,
    message: "Autentikasi berhasil",
    user: req.user,
  });
});

// USER PROFILE & ACCOUNT DELETION
app.use("/api/users/profile", userRoutes);
app.use("/api/users/account", accountRoutes);

// DAILY TARGET
app.use("/api/daily-target", dailyTargetRoutes);

// DAILY SUMMARY
app.use("/api/daily-summary", dailySummaryRoutes);

// FOOD LOG
app.use("/api/food-logs", foodLogRoutes);

// WEIGHT HISTORY
app.use("/api/weight-history", weightHistoryRoutes);

// WATER LOG
app.use("/api/water-logs", waterLogRoutes);

// MEAL PLAN
app.use("/api/meal-plans", mealPlanRoutes);

// AI RESULTS
app.use("/api/ai-results", heavyEndpointLimiter, aiResultRoutes);

// RECOMMENDATIONS
app.use("/api/recommendations", recommendationRoutes);

// IMAGE UPLOAD
app.use("/api/uploads", heavyEndpointLimiter, uploadRoutes);

// 404 FALLBACK
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: "Endpoint tidak ditemukan",
  });
});

// CENTRALIZED ERROR HANDLER
app.use(errorHandler);

if (require.main === module) {
  app.listen(PORT, () => {
    logger.info({ port: PORT }, "AI Calorie Tracker Backend API started");
  });
}

module.exports = app;
