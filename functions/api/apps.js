const KEY = "catalog/apps.json";
export async function onRequestGet({ env }) {
  if (!env.APPS_BUCKET) return Response.json({ error: "Storage is not connected yet", apps: [] }, { status: 503 });
  const obj = await env.APPS_BUCKET.get(KEY);
  const catalog = obj ? await obj.json() : { apps: [] };
  return Response.json({ apps: (catalog.apps || []).filter(app => app.visible !== false) }, {
    headers: { "cache-control": "public, max-age=30", "x-content-type-options": "nosniff" }
  });
}