import { NextRequest, NextResponse } from "next/server";
import { forwardAuthorized, setTokenCookies } from "../../../lib/session";

async function forward(request: NextRequest): Promise<NextResponse> {
  const result = await forwardAuthorized(request, "/regie/campagnes", request.nextUrl.search);
  if (result.tokens) {
    const response = result.response;
    setTokenCookies(response, result.tokens);
  }
  return result.response;
}

export const GET = forward;
export const POST = forward;
export const PATCH = forward;
