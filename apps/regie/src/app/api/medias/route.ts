import { NextRequest, NextResponse } from "next/server";
import { forwardAuthorized, setTokenCookies } from "../../../lib/session";

export async function GET(request: NextRequest): Promise<NextResponse> {
  const result = await forwardAuthorized(request, "/media/moderation-queue", request.nextUrl.search);
  if (result.tokens) setTokenCookies(result.response, result.tokens);
  return result.response;
}
