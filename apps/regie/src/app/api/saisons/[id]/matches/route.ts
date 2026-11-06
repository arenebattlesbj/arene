import { NextRequest, NextResponse } from "next/server";
import { forwardAuthorized, setTokenCookies } from "../../../../../lib/session";

export async function GET(
  request: NextRequest,
  context: { params: Promise<{ id: string }> },
): Promise<NextResponse> {
  const { id } = await context.params;
  if (!/^[\da-f-]{36}$/iu.test(id)) {
    return NextResponse.json({ message: "Identifiant de saison invalide." }, { status: 400 });
  }
  const result = await forwardAuthorized(
    request,
    `/seasons/${encodeURIComponent(id)}/matches`,
    request.nextUrl.search,
  );
  if (result.tokens) setTokenCookies(result.response, result.tokens);
  return result.response;
}
