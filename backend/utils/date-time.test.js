const { test } = require("node:test");
const assert = require("node:assert/strict");
const { assertValidLocalDate, assertValidTimezoneId } = require("./date-time");

test("Menerima tanggal kalender dan timezone IANA yang valid", () => {
  assert.doesNotThrow(() => assertValidLocalDate("2026-12-31"));
  assert.doesNotThrow(() => assertValidLocalDate("2024-02-29")); // tahun kabisat
  assert.doesNotThrow(() => assertValidTimezoneId("Asia/Jakarta"));
  assert.doesNotThrow(() => assertValidTimezoneId("Asia/Makassar"));
  assert.doesNotThrow(() => assertValidTimezoneId("UTC"));
});

test("Menolak tanggal kalender mustahil dan timezone fiktif", () => {
  assert.throws(() => assertValidLocalDate("2026-02-31"), /tidak valid/);
  assert.throws(() => assertValidLocalDate("2025-02-29"), /tidak valid/);
  assert.throws(() => assertValidLocalDate("2026-13-01"), /tidak valid/);
  assert.throws(() => assertValidLocalDate("31-12-2026"), /YYYY-MM-DD/);
  assert.throws(() => assertValidTimezoneId("Fake/Zone"), /tidak valid|IANA/);
  assert.throws(() => assertValidTimezoneId("Asia Jakarta"), /tidak valid|IANA/);
});
