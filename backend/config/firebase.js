const {
  initializeApp,
  applicationDefault,
  cert,
  getApps,
} = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");

const isTestOrEmulator =
  process.env.NODE_ENV === "test" ||
  Boolean(process.env.FIRESTORE_EMULATOR_HOST);

function parseServiceAccountJson(rawInput) {
  let text = String(rawInput).trim();
  if (
    (text.startsWith('"') && text.endsWith('"')) ||
    (text.startsWith("'") && text.endsWith("'"))
  ) {
    text = text.slice(1, -1).trim();
  }

  // Support Base64-encoded service account JSON (handy for Vercel env vars)
  if (
    !text.startsWith("{") &&
    /^[A-Za-z0-9+/=\s]+$/.test(text) &&
    text.length > 100
  ) {
    try {
      const decoded = Buffer.from(text.replace(/\s+/g, ""), "base64")
        .toString("utf8")
        .trim();
      if (decoded.startsWith("{")) {
        text = decoded;
      }
    } catch {
      // Fall through to JSON.parse validation below
    }
  }

  const parsed = JSON.parse(text);
  if (!parsed || typeof parsed !== "object") {
    throw new Error("Struktur JSON service account tidak valid");
  }
  if (typeof parsed.private_key === "string") {
    parsed.private_key = parsed.private_key.replace(/\\n/g, "\n");
  }
  return parsed;
}

function buildCredential() {
  if (isTestOrEmulator) {
    return { credential: undefined, issue: null };
  }

  const rawJson = (process.env.FIREBASE_SERVICE_ACCOUNT_JSON || "").trim();
  if (rawJson) {
    let parsed;
    try {
      parsed = parseServiceAccountJson(rawJson);
    } catch {
      return {
        credential: null,
        issue:
          "FIREBASE_SERVICE_ACCOUNT_JSON bukan JSON valid (pastikan seluruh isi file JSON service account, bukan email).",
      };
    }
    try {
      return { credential: cert(parsed), issue: null };
    } catch {
      return {
        credential: null,
        issue:
          "FIREBASE_SERVICE_ACCOUNT_JSON tidak lolos validasi cert() Firebase Admin (cek private_key, client_email, project_id).",
      };
    }
  }

  if (process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    return { credential: applicationDefault(), issue: null };
  }

  return {
    credential: null,
    issue:
      "Kredensial Firebase Admin belum diatur (isi FIREBASE_SERVICE_ACCOUNT_JSON di Environment Variables hosting).",
  };
}

const projectId = process.env.FIREBASE_PROJECT_ID || "ai-calorie-tracker-2cae2";

let app = null;
let db = null;
let auth = null;
let firebaseInitError = null;
let firebaseReady = false;

try {
  const { credential, issue } = buildCredential();
  if (issue) {
    firebaseInitError = issue;
    // Initialize bare app so module-level db.collection(...) imports do not crash
    // /health, /privacy-policy, /terms, or /delete-account; /api/* is gated by isFirebaseReady().
    app = getApps().length ? getApps()[0] : initializeApp({ projectId });
    db = getFirestore(app);
    auth = getAuth(app);
  } else {
    const appOptions = { projectId };
    if (credential) {
      appOptions.credential = credential;
    }
    app = getApps().length ? getApps()[0] : initializeApp(appOptions);
    db = getFirestore(app);
    auth = getAuth(app);
    firebaseReady = true;
  }
} catch (err) {
  firebaseInitError = `Inisialisasi Firebase Admin gagal (${err && err.code ? err.code : "init_error"}).`;
  app = getApps().length ? getApps()[0] : initializeApp({ projectId });
  db = getFirestore(app);
  auth = getAuth(app);
}

module.exports = {
  app,
  db,
  auth,
  isFirebaseReady: () => firebaseReady,
  getFirebaseInitError: () => firebaseInitError,
};
