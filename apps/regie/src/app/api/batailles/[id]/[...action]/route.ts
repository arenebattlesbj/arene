import { NextRequest, NextResponse } from "next/server";
import { forwardAuthorized, setTokenCookies } from "../../../../../lib/session";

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

  const result = await forwardAuthorized(request, `/battles/${encodeURIComponent(id)}/${path}`, request.nextUrl.search);
  if (result.tokens) {
    setTokenCookies(result.response, result.tokens);
  }
  return result.response;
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
