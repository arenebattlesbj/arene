import { NextRequest, NextResponse } from "next/server";
import { forwardAuthorized, setTokenCookies } from "../../../../../../../lib/session";

export async function POST(
  request: NextRequest,
  context: { params: Promise<{ id: string; matchId: string }> },
): Promise<NextResponse> {
  const { id, matchId } = await context.params;
  if (![id, matchId].every((value) => /^[\da-f-]{36}$/iu.test(value))) {
    return NextResponse.json({ message: "Identifiant de saison ou de match invalide." }, { status: 400 });
  }
  const result = await forwardAuthorized(
    request,
    `/regie/seasons/${encodeURIComponent(id)}/matches/${encodeURIComponent(matchId)}/duel`,
    "",
  );
  if (result.tokens) setTokenCookies(result.response, result.tokens);
  return result.response;
}
