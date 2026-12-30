const KEY = "catalog/apps.json";
const json = (data, status = 200) => Response.json(data, { status, headers: { "cache-control": "no-store", "x-content-type-options": "nosniff" } });
const CATEGORIES = new Set(["Social", "Games", "Utilities", "Customization", "Productivity", "Education", "Other"]);

function authorized(request, env) {
  const supplied = request.headers.get("authorization") || "";
  return !!env.ADMIN_TOKEN && supplied === "Bearer " + env.ADMIN_TOKEN;
}
function formatBytes(bytes) {
  if (!bytes) return "0 B";
  const units = ["B", "KB", "MB", "GB"];
  const i = Math.min(Math.floor(Math.log(bytes) / Math.log(1024)), 3);
  return (bytes / Math.pow(1024, i)).toFixed(i ? 1 : 0) + " " + units[i];
}
async function readCatalog(bucket) {
  const obj = await bucket.get(KEY);
  const value = obj ? await obj.json() : { apps: [] };
  return { apps: Array.isArray(value.apps) ? value.apps : [] };
}

export async function onRequestGet({ request, env }) {
  if (!authorized(request, env)) return json({ error: "Unauthorized" }, 401);
  if (!env.APPS_BUCKET) return json({ error: "R2 storage is not connected" }, 503);
  try {
    return json(await readCatalog(env.APPS_BUCKET));
  } catch {
    return json({ error: "The app catalog could not be read" }, 500);
  }
}

export async function onRequestPost({ request, env }) {
  if (!authorized(request, env)) return json({ error: "Unauthorized" }, 401);
  if (!env.APPS_BUCKET) return json({ error: "R2 storage is not connected" }, 503);

  let form;
  try { form = await request.formData(); } catch { return json({ error: "Invalid multipart upload" }, 400); }
  const name = String(form.get("name") || "").trim().slice(0, 100);
  const category = String(form.get("category") || "Other").trim().slice(0, 40);
  const version = String(form.get("version") || "1.0").trim().slice(0, 30);
  const icon = String(form.get("icon") || "📱").trim().slice(0, 8);
  const description = String(form.get("description") || "").trim().slice(0, 500);
  const installUrl = String(form.get("installUrl") || "").trim().slice(0, 1000);
  const file = form.get("file");

  if (!name || !file || typeof file.arrayBuffer !== "function" || !file.name?.toLowerCase().endsWith(".ipa")) {
    return json({ error: "App name and .ipa file are required" }, 400);
  }
  if (!CATEGORIES.has(category)) return json({ error: "Choose a supported app category" }, 400);
  if (!Number.isFinite(file.size) || file.size < 4) return json({ error: "IPA file is empty or invalid" }, 400);
  if (file.size > 90 * 1024 * 1024) return json({ error: "IPA exceeds the current 90 MB upload limit" }, 413);
  if (installUrl && !/^https:\/\//i.test(installUrl)) return json({ error: "Install manifest URL must use HTTPS" }, 400);

  const header = new Uint8Array(await file.slice(0, 4).arrayBuffer());
  if (header[0] !== 0x50 || header[1] !== 0x4b) {
    return json({ error: "The selected file does not look like a ZIP-based IPA archive" }, 400);
  }

  const id = crypto.randomUUID();
  const key = "apps/" + id + ".ipa";
  try {
    await env.APPS_BUCKET.put(key, file.stream(), {
      httpMetadata: { contentType: "application/octet-stream" },
      customMetadata: { filename: file.name.slice(0, 180), uploadedAt: new Date().toISOString() }
    });
    const catalog = await readCatalog(env.APPS_BUCKET);
    const app = {
      id, name, category, version, icon, description,
      installUrl: installUrl || null,
      visible: true,
      size: formatBytes(file.size),
      downloadUrl: "/download/" + key,
      createdAt: new Date().toISOString()
    };
    catalog.apps = [app, ...catalog.apps];
    await env.APPS_BUCKET.put(KEY, JSON.stringify(catalog), {
      httpMetadata: { contentType: "application/json; charset=utf-8" }
    });
    return json({ ok: true, app }, 201);
  } catch {
    try { await env.APPS_BUCKET.delete(key); } catch {}
    return json({ error: "Upload could not be completed. Check R2 availability and try again." }, 500);
  }
}
