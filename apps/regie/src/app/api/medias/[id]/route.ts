import { NextRequest, NextResponse } from "next/server";
import { forwardAuthorized, setTokenCookies } from "../../../../lib/session";

export async function GET(request: NextRequest, context: { params: Promise<{ id: string }> }): Promise<NextResponse> {
  const { id } = await context.params;
  return forward(request, `/media/${encodeURIComponent(id)}/moderation-preview`);
}

export async function POST(request: NextRequest, context: { params: Promise<{ id: string }> }): Promise<NextResponse> {
  const { id } = await context.params;
  return forward(request, `/media/${encodeURIComponent(id)}/moderation`);
}

async function forward(request: NextRequest, upstreamPath: string): Promise<NextResponse> {
  const result = await forwardAuthorized(request, upstreamPath, request.nextUrl.search);
  if (result.tokens) setTokenCookies(result.response, result.tokens);
  return result.response;
}
