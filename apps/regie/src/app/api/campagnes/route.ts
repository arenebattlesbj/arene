import { NextRequest, NextResponse } from "next/server";

const API_PATH = "/regie/campagnes";

async function forward(request: NextRequest): Promise<NextResponse> {
  let url: URL;
  try {
    url = new URL(API_PATH, process.env.ARENE_API_URL ?? "http://localhost:3000");
  } catch {
    return NextResponse.json({ message: "L’adresse de l’API Arène est invalide." }, { status: 500 });
  }

  const headers = new Headers();
  const authorization = request.headers.get("authorization");
  if (authorization) headers.set("authorization", authorization);
  if (request.method !== "GET") headers.set("content-type", "application/json");

  let response: Response;
  try {
    response = await fetch(url, {
      method: request.method,
      headers,
      body: request.method === "GET" ? undefined : await request.text(),
      cache: "no-store",
    });
  } catch {
    return NextResponse.json({ message: "L’API Arène est momentanément indisponible." }, { status: 502 });
  }

  const responseHeaders = new Headers();
  const contentType = response.headers.get("content-type");
  if (contentType) responseHeaders.set("content-type", contentType);
  return new NextResponse(response.body, {
    status: response.status,
    headers: responseHeaders,
  });
}

export const GET = forward;
export const POST = forward;
export const PATCH = forward;
