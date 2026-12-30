const KEY = "catalog/apps.json";
const json = (data, status = 200) => Response.json(data, { status, headers: { "cache-control": "no-store", "x-content-type-options": "nosniff" } });
function authorized(request, env) {
  return !!env.ADMIN_TOKEN && request.headers.get("authorization") === "Bearer " + env.ADMIN_TOKEN;
}
async function getCatalog(env) {
  const obj = await env.APPS_BUCKET.get(KEY);
  return obj ? await obj.json() : { apps: [] };
}
export async function onRequestPatch({ request, env, params }) {
  if (!authorized(request, env)) return json({ error: "Unauthorized" }, 401);
  if (!env.APPS_BUCKET) return json({ error: "R2 storage is not connected" }, 503);
  let updates;
  try { updates = await request.json(); } catch { return json({ error: "Invalid JSON body" }, 400); }
  if (!updates || typeof updates !== "object" || Array.isArray(updates)) return json({ error: "Invalid update payload" }, 400);
  const catalog = await getCatalog(env);
  const app = (catalog.apps || []).find(item => item.id === params.id);
  if (!app) return json({ error: "App not found" }, 404);

  const allowedCategories = new Set(["Social", "Games", "Utilities", "Customization", "Productivity", "Education", "Other"]);
  for (const key of ["name", "category", "version", "icon", "description"]) {
    if (typeof updates[key] !== "string") continue;
    const value = updates[key].trim();
    if (key === "name" && !value) return json({ error: "App name cannot be empty" }, 400);
    if (key === "category" && !allowedCategories.has(value)) return json({ error: "Choose a supported app category" }, 400);
    app[key] = value.slice(0, key === "description" ? 500 : key === "icon" ? 8 : key === "version" ? 30 : 100);
  }
  if (typeof updates.visible === "boolean") app.visible = updates.visible;
  if (typeof updates.installUrl === "string") {
    const installUrl = updates.installUrl.trim();
    if (installUrl && !/^https:\/\//i.test(installUrl)) return json({ error: "Install manifest URL must use HTTPS" }, 400);
    app.installUrl = installUrl || null;
  }
  await env.APPS_BUCKET.put(KEY, JSON.stringify(catalog), { httpMetadata: { contentType: "application/json; charset=utf-8" } });
  return json({ ok: true, app });
}
export async function onRequestDelete({ request, env, params }) {
  if (!authorized(request, env)) return json({ error: "Unauthorized" }, 401);
  if (!env.APPS_BUCKET) return json({ error: "R2 storage is not connected" }, 503);
  const catalog = await getCatalog(env);
  const app = (catalog.apps || []).find(item => item.id === params.id);
  if (!app) return json({ error: "App not found" }, 404);
  const key = String(app.downloadUrl || "").replace(/^\/download\//, "");
  if (key.startsWith("apps/") && !key.includes("..")) await env.APPS_BUCKET.delete(key);
  catalog.apps = catalog.apps.filter(item => item.id !== params.id);
  await env.APPS_BUCKET.put(KEY, JSON.stringify(catalog), { httpMetadata: { contentType: "application/json; charset=utf-8" } });
  return json({ ok: true });
}
