const {
  initializeApp,
  applicationDefault,
  cert,
  getApps,
} = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");

function buildCredential() {
  if (process.env.FIREBASE_SERVICE_ACCOUNT_JSON) {
    const parsed = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT_JSON);
    return cert(parsed);
  }
  return applicationDefault();
}

const projectId = process.env.FIREBASE_PROJECT_ID || "ai-calorie-tracker-5178b";

const app = getApps().length
  ? getApps()[0]
  : initializeApp({
      credential: buildCredential(),
      projectId,
    });

const db = getFirestore(app);
const auth = getAuth(app);

module.exports = {
  app,
  db,
  auth,
};
