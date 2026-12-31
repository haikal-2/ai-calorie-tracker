const { db, auth } = require("../config/firebase");
const cloudinary = require("../config/cloudinary");
const logger = require("../utils/logger");

const USER_SUBCOLLECTIONS = [
  "food_logs",
  "water_logs",
  "weight_history",
  "meal_plans",
  "ai_results",
  "daily_targets",
  "daily_summaries",
  "recommendations",
];

async function deleteCollectionInBatches(collectionRef, batchSize = 200) {
  let deletedCount = 0;

  while (true) {
    const snapshot = await collectionRef.limit(batchSize).get();
    if (snapshot.empty) {
      break;
    }

    const batch = db.batch();
    for (const doc of snapshot.docs) {
      batch.delete(doc.ref);
    }
    await batch.commit();
    deletedCount += snapshot.size;
  }

  return deletedCount;
}

async function deleteCloudinaryUserAssets(uid) {
  const {
    CLOUDINARY_CLOUD_NAME,
    CLOUDINARY_API_KEY,
    CLOUDINARY_API_SECRET,
  } = process.env;

  if (
    !CLOUDINARY_CLOUD_NAME ||
    !CLOUDINARY_API_KEY ||
    !CLOUDINARY_API_SECRET
  ) {
    return { skipped: true };
  }

  const prefixes = [`food_images/${uid}/`, `profile_images/${uid}/`];
  for (const prefix of prefixes) {
    try {
      await cloudinary.api.delete_resources_by_prefix(prefix);
    } catch (error) {
      logger.warn(
        { prefix, err: { message: error.message } },
        "Cloudinary asset cleanup warning during account deletion"
      );
    }
  }

  return { skipped: false };
}

async function deleteUserAccount(uid, options = {}) {
  if (!uid) {
    throw new Error("UID pengguna wajib diisi");
  }

  const userRef = db.collection("users").doc(uid);
  const deletedCounts = {};

  for (const subcollection of USER_SUBCOLLECTIONS) {
    deletedCounts[subcollection] = await deleteCollectionInBatches(
      userRef.collection(subcollection)
    );
  }

  await userRef.delete();

  await deleteCloudinaryUserAssets(uid);

  if (!options.skipAuthDelete) {
    try {
      await auth.deleteUser(uid);
    } catch (error) {
      if (error.code !== "auth/user-not-found") {
        throw error;
      }
    }
  }

  logger.info({ uid, deletedCounts }, "User account and associated data permanently deleted");

  return {
    success: true,
    message: "Akun dan seluruh data terkait berhasil dihapus permanen",
    deletedCounts,
  };
}

module.exports = {
  deleteUserAccount,
  USER_SUBCOLLECTIONS,
};
