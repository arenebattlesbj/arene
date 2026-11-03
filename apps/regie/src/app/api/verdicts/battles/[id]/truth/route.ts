import { NextRequest, NextResponse } from "next/server";
import { forwardAuthorized, setTokenCookies } from "../../../../../../lib/session";

export async function POST(request: NextRequest, context: { params: Promise<{ id: string }> }) {
  const { id } = await context.params;
  if (!/^[\da-f-]{36}$/iu.test(id)) {
    return NextResponse.json({ message: "Identifiant de bataille invalide." }, { status: 400 });
  }
  const result = await forwardAuthorized(request, `/verdicts/battles/${encodeURIComponent(id)}/truth`);
  if (result.tokens) {
    setTokenCookies(result.response, result.tokens);
  }
  return result.response;
}
