const APEX = "hiair.io";
const PAGES_ORIGIN = "https://hiair-web.pages.dev";

/** Paths that must never be replaced by SPA/index HTML. */
const STATIC_ASSET =
  /\.(?:css|js|mjs|map|webp|png|jpe?g|gif|svg|ico|json|txt|xml|webmanifest|woff2?|ttf|otf)$/i;

export default {
  async fetch(request) {
    const url = new URL(request.url);
    const host = url.hostname.toLowerCase();

    // Canonical host: https://hiair.io (apex). Keep api.* and other hosts untouched
    // by only attaching this Worker to hiair.io / www.hiair.io routes.
    if (host === `www.${APEX}` || url.protocol === "http:") {
      const canonical = new URL(url.pathname + url.search, `https://${APEX}`);
      return Response.redirect(canonical.toString(), 301);
    }

    const target = new URL(url.pathname + url.search, PAGES_ORIGIN);
    const upstream = await fetch(new Request(target, request));
    const contentType = (upstream.headers.get("content-type") || "").toLowerCase();

    // Cloudflare Pages SPA fallback can return index.html with 200 for missing assets.
    // That breaks CSS/images in Safari and other browsers — fail closed with 404.
    if (
      STATIC_ASSET.test(url.pathname) &&
      (upstream.status === 404 || contentType.includes("text/html"))
    ) {
      return new Response("Not Found", {
        status: 404,
        headers: {
          "content-type": "text/plain; charset=utf-8",
          "cache-control": "no-store",
          "Strict-Transport-Security": "max-age=31536000; includeSubDomains",
        },
      });
    }

    const response = new Response(upstream.body, upstream);
    response.headers.set(
      "Strict-Transport-Security",
      "max-age=31536000; includeSubDomains",
    );
    return response;
  },
};
