import { NextRequest, NextResponse } from "next/server";

async function forward(request: NextRequest): Promise<NextResponse> {
  const url = new URL("/battles", process.env.ARENE_API_URL ?? "http://localhost:3000");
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

export const GET = forward;
export const POST = forward;
