import { NextRequest, NextResponse } from "next/server";
import { forwardAuthorized, setTokenCookies } from "../../../../../lib/session";

const KINDS = new Set(["posts", "stories", "comments"]);

export async function POST(request: NextRequest, context: { params: Promise<{ kind: string; id: string }> }): Promise<NextResponse> {
  const { kind, id } = await context.params;
  if (!KINDS.has(kind) || !/^[\da-f-]{36}$/iu.test(id)) {
    return NextResponse.json({ message: "Contenu à modérer invalide." }, { status: 400 });
  }
  const result = await forwardAuthorized(request, `/posts/moderation/${kind}/${encodeURIComponent(id)}`);
  if (result.tokens) setTokenCookies(result.response, result.tokens);
  return result.response;
}
