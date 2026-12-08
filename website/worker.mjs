import release from "./release.json" with { type: "json" };
import { pageView, download } from "./product-analytics.mjs";

const host = "nano.thirdeyeds.com";
const pages = new Set(["/", "/feedback", "/privacy"]);

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    const production = url.hostname === host;
    if (production && url.protocol === "http:") {
      url.protocol = "https:";
      return Response.redirect(url, 308);
    }
    if (url.pathname === "/_analytics/view") {
      return production ? pageView(request, env, ctx, "nano", pages) : new Response(null, { status: 404 });
    }
    if (url.pathname !== "/download" && url.pathname !== "/download/") return env.ASSETS.fetch(request);
    if (request.method !== "GET" && request.method !== "HEAD") {
      return new Response(null, { status: 405, headers: { Allow: "GET, HEAD", "Cache-Control": "no-store" } });
    }

    const assetUrl = new URL("/download", url);
    const asset = await env.ASSETS.fetch(new Request(assetUrl, request));
    if (!asset.ok && asset.status !== 304 && asset.status !== 416) {
      await asset.body?.cancel();
      return new Response("Download temporarily unavailable", { status: 503, headers: { "Cache-Control": "no-store" } });
    }
    const filename = release.downloadUrl.split("/").at(-1);
    const headers = new Headers(asset.headers);
    headers.set("Content-Type", filename.endsWith(".dmg") ? "application/x-apple-diskimage" : "application/zip");
    headers.set("Content-Disposition", 'attachment; filename="' + filename + '"');
    headers.set("Cache-Control", "private, no-store, max-age=0");
    headers.set("X-Robots-Tag", "noindex, nofollow");
    if (production) download(request, asset, env, ctx, "nano", "/download", filename);
    return new Response(asset.body, { status: asset.status, headers });
  },
};
