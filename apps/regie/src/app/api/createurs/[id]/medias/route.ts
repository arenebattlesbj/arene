import { NextRequest, NextResponse } from "next/server";
import { forwardAuthorized, setTokenCookies } from "../../../../../lib/session";

export async function GET(request: NextRequest, context: { params: Promise<{ id: string }> }): Promise<NextResponse> {
  const { id } = await context.params;
  const result = await forwardAuthorized(request, `/regie/createurs/${encodeURIComponent(id)}/medias`, request.nextUrl.search);
  if (result.tokens) setTokenCookies(result.response, result.tokens);
  return result.response;
}
