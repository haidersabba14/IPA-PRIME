import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { onRequestGet as getPublicApps } from "../functions/api/apps.js";
import { onRequestGet as getAdminApps, onRequestPost as uploadApp } from "../functions/api/admin/apps.js";
import { onRequestPatch, onRequestDelete } from "../functions/api/admin/apps/[id].js";

class MemoryBucket {
  constructor(initial = { apps: [] }) {
    this.objects = new Map([["catalog/apps.json", JSON.stringify(initial)]]);
    this.deleted = [];
  }
  async get(key) {
    if (!this.objects.has(key)) return null;
    const value = this.objects.get(key);
    return { json: async () => JSON.parse(value) };
  }
  async put(key, value) {
    if (typeof value === "string") this.objects.set(key, value);
    else this.objects.set(key, value);
  }
  async delete(key) {
    this.deleted.push(key);
    this.objects.delete(key);
  }
  catalog() {
    return JSON.parse(this.objects.get("catalog/apps.json") || '{"apps":[]}');
  }
}
const envFor = bucket => ({ APPS_BUCKET: bucket, ADMIN_TOKEN: "test-secret" });
const auth = { authorization: "Bearer test-secret" };

test("public catalog hides unpublished apps", async () => {
  const bucket = new MemoryBucket({ apps: [{ id: "shown", visible: true }, { id: "hidden", visible: false }] });
  const response = await getPublicApps({ env: envFor(bucket) });
  assert.equal(response.status, 200);
  assert.deepEqual((await response.json()).apps.map(app => app.id), ["shown"]);
});

test("public catalog reports missing storage clearly", async () => {
  const response = await getPublicApps({ env: {} });
  assert.equal(response.status, 503);
});

test("admin catalog rejects requests without the admin token", async () => {
  const response = await getAdminApps({ request: new Request("https://ipa-prime.pages.dev/api/admin/apps"), env: envFor(new MemoryBucket()) });
  assert.equal(response.status, 401);
});

test("IPA upload rejects files without a ZIP signature", async () => {
  const bucket = new MemoryBucket();
  const form = new FormData();
  form.set("name", "Fake app");
  form.set("category", "Utilities");
  form.set("file", new File([new Uint8Array([0, 1, 2, 3])], "fake.ipa"));
  const request = new Request("https://ipa-prime.pages.dev/api/admin/apps", { method: "POST", headers: auth, body: form });
  const response = await uploadApp({ request, env: envFor(bucket) });
  assert.equal(response.status, 400);
  assert.equal(bucket.catalog().apps.length, 0);
});

test("IPA upload stores a valid ZIP-based IPA and catalog entry", async () => {
  const bucket = new MemoryBucket();
  const form = new FormData();
  form.set("name", "Sample App");
  form.set("category", "Utilities");
  form.set("version", "1.2.3");
  form.set("description", "A test archive");
  form.set("file", new File([new Uint8Array([0x50, 0x4b, 0x03, 0x04, 1, 2, 3])], "sample.ipa"));
  const request = new Request("https://ipa-prime.pages.dev/api/admin/apps", { method: "POST", headers: auth, body: form });
  const response = await uploadApp({ request, env: envFor(bucket) });
  assert.equal(response.status, 201);
  const payload = await response.json();
  assert.equal(payload.app.name, "Sample App");
  assert.equal(bucket.catalog().apps[0].id, payload.app.id);
  assert.match(payload.app.downloadUrl, /^\/download\/apps\//);
});

test("admin metadata updates validate categories and preserve valid changes", async () => {
  const bucket = new MemoryBucket({ apps: [{ id: "a1", name: "Old", category: "Other", visible: true }] });
  const invalid = await onRequestPatch({
    request: new Request("https://ipa-prime.pages.dev/api/admin/apps/a1", { method: "PATCH", headers: { ...auth, "content-type": "application/json" }, body: JSON.stringify({ category: "Unknown" }) }),
    env: envFor(bucket), params: { id: "a1" }
  });
  assert.equal(invalid.status, 400);
  const valid = await onRequestPatch({
    request: new Request("https://ipa-prime.pages.dev/api/admin/apps/a1", { method: "PATCH", headers: { ...auth, "content-type": "application/json" }, body: JSON.stringify({ name: "New", visible: false }) }),
    env: envFor(bucket), params: { id: "a1" }
  });
  assert.equal(valid.status, 200);
  assert.equal(bucket.catalog().apps[0].name, "New");
  assert.equal(bucket.catalog().apps[0].visible, false);
});

test("deleting an app removes its IPA object and catalog record", async () => {
  const bucket = new MemoryBucket({ apps: [{ id: "a1", downloadUrl: "/download/apps/a1.ipa" }] });
  const response = await onRequestDelete({
    request: new Request("https://ipa-prime.pages.dev/api/admin/apps/a1", { method: "DELETE", headers: auth }),
    env: envFor(bucket), params: { id: "a1" }
  });
  assert.equal(response.status, 200);
  assert.deepEqual(bucket.catalog().apps, []);
  assert.deepEqual(bucket.deleted, ["apps/a1.ipa"]);
});

test("web storefront inline JavaScript parses without syntax errors", async () => {
  const html = await readFile(new URL("../public/index.html", import.meta.url), "utf8");
  const scripts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)];
  assert.ok(scripts.length > 0);
  for (const script of scripts) assert.doesNotThrow(() => new Function(script[1]));
});

test("PWA manifest is valid JSON and has the correct application identity", async () => {
  const manifest = JSON.parse(await readFile(new URL("../public/manifest.webmanifest", import.meta.url), "utf8"));
  assert.equal(manifest.name, "IPA PRIME");
  assert.equal(manifest.display, "standalone");
});
