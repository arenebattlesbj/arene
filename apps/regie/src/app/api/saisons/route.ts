import { NextRequest, NextResponse } from "next/server";
import { forwardAuthorized, setTokenCookies } from "../../../lib/session";

async function forward(
  request: NextRequest,
  path: string,
): Promise<NextResponse> {
  const result = await forwardAuthorized(request, path, request.nextUrl.search);
  if (result.tokens) setTokenCookies(result.response, result.tokens);
  return result.response;
}

export async function GET(request: NextRequest): Promise<NextResponse> {
  return forward(request, "/seasons/current");
}

export async function POST(request: NextRequest): Promise<NextResponse> {
  return forward(request, "/regie/seasons");
}
