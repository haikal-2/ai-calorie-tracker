const { test } = require("node:test");
const assert = require("node:assert/strict");
const {
  detectImageMagicBytes,
  ALLOWED_MIME_TYPES,
} = require("./upload.middleware");

test("Magic bytes mendeteksi JPEG, PNG, dan WebP valid", () => {
  const jpeg = Buffer.from([
    0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46, 0x49, 0x46, 0x00, 0x01,
  ]);
  const png = Buffer.from([
    0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d,
  ]);
  const webp = Buffer.concat([
    Buffer.from("RIFF", "ascii"),
    Buffer.from([0x24, 0x00, 0x00, 0x00]),
    Buffer.from("WEBP", "ascii"),
  ]);

  assert.equal(detectImageMagicBytes(jpeg), "image/jpeg");
  assert.equal(detectImageMagicBytes(png), "image/png");
  assert.equal(detectImageMagicBytes(webp), "image/webp");
});

test("Magic bytes menolak SVG, teks biasa, dan buffer kosong", () => {
  const svg = Buffer.from("<svg xmlns='http://www.w3.org/2000/svg'><script>alert(1)</script></svg>");
  const txt = Buffer.from("not an image file at all");

  assert.equal(detectImageMagicBytes(svg), null);
  assert.equal(detectImageMagicBytes(txt), null);
  assert.equal(detectImageMagicBytes(Buffer.alloc(4)), null);
  assert.equal(ALLOWED_MIME_TYPES.has("image/svg+xml"), false);
});
