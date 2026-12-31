const { test } = require("node:test");
const assert = require("node:assert/strict");
const { errorHandler, classifyErrorStatus } = require("./error.middleware");

function createMockRes() {
  return {
    headersSent: false,
    statusCode: 200,
    body: null,
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(payload) {
      this.body = payload;
      return this;
    },
  };
}

test("Error internal Firestore/Node tidak dibocorkan ke klien (HTTP 500 generik)", () => {
  const res = createMockRes();
  const internalErr = new Error(
    "7 PERMISSION_DENIED: projects/ai-calorie-tracker-5178b/databases/(default) secret stack"
  );

  errorHandler(internalErr, {}, res, () => {});

  assert.equal(res.statusCode, 500);
  assert.equal(res.body.success, false);
  assert.equal(res.body.message, "Terjadi kesalahan internal pada server");
  assert.equal(res.body.message.includes("PERMISSION_DENIED"), false);
});

test("Error validasi mengembalikan HTTP 400 dan not found mengembalikan HTTP 404", () => {
  assert.equal(classifyErrorStatus(new Error("Field calories wajib diisi")), 400);
  assert.equal(classifyErrorStatus(new Error("Catatan makanan tidak ditemukan")), 404);
  assert.equal(classifyErrorStatus({ type: "entity.too.large" }), 413);
});
