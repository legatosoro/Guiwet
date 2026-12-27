import guiWetScript from "../../GuiWet.ps1";

const BASE_HEADERS = {
  "X-Content-Type-Options": "nosniff",
  "Strict-Transport-Security": "max-age=31536000; includeSubDomains",
  "Referrer-Policy": "no-referrer",
} as const;

export default {
  async fetch(request: Request): Promise<Response> {
    const url = new URL(request.url);

    // Solo HTTPS: redirige peticiones HTTP hacia HTTPS en el dominio oficial.
    if (url.protocol !== "https:") {
      const target = `https://${url.host}${url.pathname}${url.search}`;
      return new Response(null, {
        status: 301,
        headers: {
          ...BASE_HEADERS,
          Location: target,
        },
      });
    }

    if (url.pathname !== "/") {
      return new Response("Not Found\n", {
        status: 404,
        headers: {
          ...BASE_HEADERS,
          "Content-Type": "text/plain; charset=utf-8",
        },
      });
    }

    if (request.method !== "GET" && request.method !== "HEAD") {
      return new Response("Method Not Allowed\n", {
        status: 405,
        headers: {
          ...BASE_HEADERS,
          Allow: "GET, HEAD",
          "Content-Type": "text/plain; charset=utf-8",
        },
      });
    }

    const headers = {
      ...BASE_HEADERS,
      "Content-Type": "text/plain; charset=utf-8",
      "Cache-Control": "public, max-age=300",
    };

    console.log(
      JSON.stringify({
        message: "serve guiwet script",
        method: request.method,
        path: url.pathname,
      }),
    );

    if (request.method === "HEAD") {
      return new Response(null, {
        status: 200,
        headers: {
          ...headers,
          "Content-Length": String(guiWetScript.byteLength),
        },
      });
    }

    return new Response(guiWetScript, {
      status: 200,
      headers,
    });
  },
} satisfies ExportedHandler;
