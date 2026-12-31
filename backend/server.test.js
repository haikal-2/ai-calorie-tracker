const { describe, it, before, after } = require("node:test");
const assert = require("node:assert/strict");
const http = require("node:http");

process.env.NODE_ENV = "test";
const app = require("./server");

let server;
let baseUrl;

function request(path, method = "GET") {
  return new Promise((resolve, reject) => {
    const url = new URL(path, baseUrl);
    const req = http.request(url, { method }, (res) => {
      let body = "";
      res.on("data", (chunk) => {
        body += chunk;
      });
      res.on("end", () => {
        resolve({
          status: res.statusCode,
          headers: res.headers,
          body,
        });
      });
    });
    req.on("error", reject);
    req.end();
  });
}

describe("Express Server Security & Legal Routes (F-13 & F-18)", () => {
  before(async () => {
    await new Promise((resolve) => {
      server = app.listen(0, "127.0.0.1", () => {
        const addr = server.address();
        baseUrl = `http://127.0.0.1:${addr.port}`;
        resolve();
      });
    });
  });

  after(async () => {
    if (server) {
      await new Promise((resolve) => server.close(resolve));
    }
  });

  it("GET /health mengembalikan 200 OK dan header keamanan helmet", async () => {
    const res = await request("/health");
    assert.equal(res.status, 200);
    assert.equal(res.headers["x-content-type-options"], "nosniff");
    const json = JSON.parse(res.body);
    assert.equal(json.status, "ok");
  });

  it("Halaman publik /privacy-policy, /terms, dan /delete-account mengembalikan 200 HTML", async () => {
    for (const path of ["/privacy-policy", "/terms", "/delete-account"]) {
      const res = await request(path);
      assert.equal(res.status, 200);
      assert.match(res.headers["content-type"], /text\/html/);
      assert.match(res.body, /AI Calorie Tracker/);
    }
  });

  it("Endpoint terlindungi menolak request tanpa Bearer token (401)", async () => {
    const res = await request("/api/users/account", "DELETE");
    assert.equal(res.status, 401);
  });

  it("Endpoint tidak dikenal mengembalikan 404 JSON rapi", async () => {
    const res = await request("/api/tidak-ada");
    assert.equal(res.status, 404);
    const json = JSON.parse(res.body);
    assert.equal(json.success, false);
  });
});
