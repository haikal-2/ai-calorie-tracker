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

function buildCredential() {
  if (isTestOrEmulator) {
    return undefined;
  }

  if (process.env.FIREBASE_SERVICE_ACCOUNT_JSON) {
    let parsed;
    try {
      parsed = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT_JSON);
    } catch {
      throw new Error(
        "FIREBASE_SERVICE_ACCOUNT_JSON tidak valid: wajib berisi string JSON lengkap dari Service Account key (bukan alamat email)."
      );
    }
    return cert(parsed);
  }
  return applicationDefault();
}

const projectId = process.env.FIREBASE_PROJECT_ID || "ai-calorie-tracker-5178b";

const appOptions = { projectId };
const credential = buildCredential();
if (credential) {
  appOptions.credential = credential;
}

const app = getApps().length ? getApps()[0] : initializeApp(appOptions);

const db = getFirestore(app);
const auth = getAuth(app);

module.exports = {
  app,
  db,
  auth,
};
