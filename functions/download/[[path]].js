export async function onRequestGet({ env, params }) {
  if (!env.APPS_BUCKET) return new Response("Storage is not connected", { status: 503 });
  const path = Array.isArray(params.path) ? params.path.join("/") : String(params.path || "");
  const key = decodeURIComponent(path);
  if (!key.startsWith("apps/") || key.includes("..")) return new Response("Not found", { status: 404 });
  const obj = await env.APPS_BUCKET.get(key);
  if (!obj) return new Response("Not found", { status: 404 });
  const headers = new Headers();
  obj.writeHttpMetadata(headers);
  headers.set("content-type", "application/octet-stream");
  const filename = String(obj.customMetadata?.filename || "application.ipa").replace(/["\\\r\n]/g, "_");
  headers.set("content-disposition", 'attachment; filename="' + filename + '"');
  headers.set("x-content-type-options", "nosniff");
  headers.set("cache-control", "public, max-age=300");
  return new Response(obj.body, { headers });
}