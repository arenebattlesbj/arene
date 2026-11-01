import { NextRequest, NextResponse } from "next/server";

const ALLOWED_ACTIONS = new Set([
  "preparation",
  "start",
  "rounds",
  "performances",
  "vote/open",
  "jury",
  "reveal",
  "pause",
  "resume",
  "replay",
  "moments",
  "end",
  "events",
]);

async function forward(
  request: NextRequest,
  context: { params: Promise<{ id: string; action: string[] }> },
): Promise<NextResponse> {
  const { id, action } = await context.params;
  const path = action.join("/");
  if (!/^[\da-f-]{36}$/iu.test(id) || !ALLOWED_ACTIONS.has(path)) {
    return NextResponse.json({ message: "Commande de bataille invalide." }, { status: 400 });
  }

  const url = new URL(`/battles/${encodeURIComponent(id)}/${path}`, process.env.ARENE_API_URL ?? "http://localhost:3000");
  if (request.method === "GET") url.search = request.nextUrl.search;
  const headers = new Headers();
  const authorization = request.headers.get("authorization");
  if (authorization) headers.set("authorization", authorization);
  if (request.method === "POST") headers.set("content-type", "application/json");

  let response: Response;
  try {
    response = await fetch(url, {
      method: request.method,
      headers,
      body: request.method === "POST" ? await request.text() : undefined,
      cache: "no-store",
    });
  } catch {
    return NextResponse.json({ message: "L’API Arène est momentanément indisponible." }, { status: 502 });
  }

  return new NextResponse(response.body, {
    status: response.status,
    headers: response.headers.get("content-type")
      ? { "content-type": response.headers.get("content-type")! }
      : undefined,
  });
}

export async function GET(request: NextRequest, context: Parameters<typeof forward>[1]) {
  if (context.params && (await context.params).action.join("/") !== "events") {
    return NextResponse.json({ message: "Lecture de bataille invalide." }, { status: 405 });
  }
  return forward(request, context);
}

export async function POST(request: NextRequest, context: Parameters<typeof forward>[1]) {
  if ((await context.params).action.join("/") === "events") {
    return NextResponse.json({ message: "Commande de bataille invalide." }, { status: 405 });
  }
  return forward(request, context);
}
