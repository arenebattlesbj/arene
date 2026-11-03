import { NextRequest, NextResponse } from "next/server";
import { forwardAuthorized, setTokenCookies } from "../../../lib/session";

async function forward(request: NextRequest, upstreamPath: string): Promise<NextResponse> {
  const result = await forwardAuthorized(request, upstreamPath, request.nextUrl.search);
  if (result.tokens) setTokenCookies(result.response, result.tokens);
  return result.response;
}

export function GET(request: NextRequest) { return forward(request, "/regie/duels"); }
export function POST(request: NextRequest) { return forward(request, "/duels"); }
