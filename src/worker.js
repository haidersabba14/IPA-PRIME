const CATALOG_KEY = "catalog/apps.json";
const json = (data, status = 200) => new Response(JSON.stringify(data), {
  status, headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store", "x-content-type-options": "nosniff" }
});
const unauthorized = () => json({ error: "Unauthorized" }, 401);

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === "OPTIONS") return new Response(null, { headers: corsHeaders() });

    if (url.pathname === "/api/apps" && request.method === "GET") {
      const obj = await env.APPS_BUCKET.get(CATALOG_KEY);
      const data = obj ? await obj.json() : { apps: [] };
      return json({ apps: (data.apps || []).filter(app => app.visible !== false) });
    }

    if (url.pathname === "/api/admin/apps" && request.method === "GET") {
      if (!env.ADMIN_TOKEN || request.headers.get("authorization") !== "Bearer " + env.ADMIN_TOKEN) return unauthorized();
      const obj = await env.APPS_BUCKET.get(CATALOG_KEY);
      return json(obj ? await obj.json() : { apps: [] });
    }

    if (url.pathname.startsWith("/download/") && request.method === "GET") {
      const key = decodeURIComponent(url.pathname.slice("/download/".length));
      if (!key.startsWith("apps/") || key.includes("..")) return json({ error: "Not found" }, 404);
      const obj = await env.APPS_BUCKET.get(key);
      if (!obj) return json({ error: "Not found" }, 404);
      const headers = new Headers();
      obj.writeHttpMetadata(headers);
      headers.set("content-type", "application/octet-stream");
      headers.set("content-disposition", 'attachment; filename="' + (obj.customMetadata?.filename || "application.ipa").replace(/["\\\r\n]/g, "_") + '"');
      headers.set("x-content-type-options", "nosniff");
      headers.set("cache-control", "public, max-age=300");
      return new Response(obj.body, { headers });
    }

    if (url.pathname === "/api/admin/apps" && request.method === "POST") {
      if (!env.ADMIN_TOKEN || request.headers.get("authorization") !== "Bearer " + env.ADMIN_TOKEN) return unauthorized();
      const form = await request.formData();
      const name = String(form.get("name") || "").trim().slice(0, 100);
      const category = String(form.get("category") || "Other").slice(0, 40);
      const version = String(form.get("version") || "1.0").slice(0, 30);
      const icon = String(form.get("icon") || "📱").slice(0, 8);
      const description = String(form.get("description") || "").slice(0, 500);
      const installUrl = String(form.get("installUrl") || "").trim().slice(0, 1000);
      if (installUrl && !/^https:\/\//i.test(installUrl)) return json({ error: "Install manifest URL must use HTTPS" }, 400);
      const file = form.get("file");
      if (!name || !file || typeof file.arrayBuffer !== "function" || !file.name?.toLowerCase().endsWith(".ipa")) return json({ error: "App name and .ipa file are required" }, 400);
      // Keep this conservative for standard Worker request-body limits.
      const maxBytes = 90 * 1024 * 1024;
      if (file.size > maxBytes) return json({ error: "IPA exceeds the current 90 MB upload limit. Large-file direct-to-R2 uploads can be added next." }, 413);
      const id = crypto.randomUUID();
      const key = "apps/" + id + ".ipa";
      await env.APPS_BUCKET.put(key, await file.arrayBuffer(), {
        httpMetadata: { contentType: "application/octet-stream" },
        customMetadata: { filename: file.name.slice(0, 180), uploadedAt: new Date().toISOString() }
      });
      const catalogObj = await env.APPS_BUCKET.get(CATALOG_KEY);
      const catalog = catalogObj ? await catalogObj.json() : { apps: [] };
      const app = { id, name, category, version, icon, description, installUrl: installUrl || null, visible: true, size: formatBytes(file.size), downloadUrl: "/download/" + key, createdAt: new Date().toISOString() };
      catalog.apps = [app, ...(Array.isArray(catalog.apps) ? catalog.apps : [])];
      await env.APPS_BUCKET.put(CATALOG_KEY, JSON.stringify(catalog), { httpMetadata: { contentType: "application/json; charset=utf-8" } });
      return json({ ok: true, app }, 201);
    }

    if (url.pathname.startsWith("/api/admin/apps/") && request.method === "PATCH") {
      if (!env.ADMIN_TOKEN || request.headers.get("authorization") !== "Bearer " + env.ADMIN_TOKEN) return unauthorized();
      const id = url.pathname.split("/").pop();
      const updates = await request.json();
      const obj = await env.APPS_BUCKET.get(CATALOG_KEY);
      const catalog = obj ? await obj.json() : { apps: [] };
      const app = (catalog.apps || []).find(x => x.id === id);
      if (!app) return json({ error: "App not found" }, 404);
      for (const key of ["name", "category", "version", "icon", "description"]) {
        if (typeof updates[key] === "string") app[key] = updates[key].slice(0, key === "description" ? 500 : 100);
      }
      if (typeof updates.visible === "boolean") app.visible = updates.visible;
      if (typeof updates.installUrl === "string") {
        if (updates.installUrl && !/^https:\/\//i.test(updates.installUrl)) return json({ error: "Install manifest URL must use HTTPS" }, 400);
        app.installUrl = updates.installUrl || null;
      }
      await env.APPS_BUCKET.put(CATALOG_KEY, JSON.stringify(catalog), { httpMetadata: { contentType: "application/json; charset=utf-8" } });
      return json({ ok: true, app });
    }

    if (url.pathname.startsWith("/api/admin/apps/") && request.method === "DELETE") {
      if (!env.ADMIN_TOKEN || request.headers.get("authorization") !== "Bearer " + env.ADMIN_TOKEN) return unauthorized();
      const id = url.pathname.split("/").pop();
      const catalogObj = await env.APPS_BUCKET.get(CATALOG_KEY);
      const catalog = catalogObj ? await catalogObj.json() : { apps: [] };
      const app = (catalog.apps || []).find(x => x.id === id);
      if (!app) return json({ error: "App not found" }, 404);
      const key = app.downloadUrl?.replace(/^\/download\//, "");
      if (key?.startsWith("apps/")) await env.APPS_BUCKET.delete(key);
      catalog.apps = catalog.apps.filter(x => x.id !== id);
      await env.APPS_BUCKET.put(CATALOG_KEY, JSON.stringify(catalog), { httpMetadata: { contentType: "application/json; charset=utf-8" } });
      return json({ ok: true });
    }

    // Serve the static website for all non-API paths.
    return env.ASSETS.fetch(request);
  }
};

function formatBytes(bytes) {
  if (!bytes) return "0 B";
  const units = ["B", "KB", "MB", "GB"];
  const i = Math.min(Math.floor(Math.log(bytes) / Math.log(1024)), 3);
  return (bytes / Math.pow(1024, i)).toFixed(i ? 1 : 0) + " " + units[i];
}
function corsHeaders() {
  return { "access-control-allow-origin": "*", "access-control-allow-methods": "GET,POST,DELETE,OPTIONS", "access-control-allow-headers": "content-type,authorization" };
}