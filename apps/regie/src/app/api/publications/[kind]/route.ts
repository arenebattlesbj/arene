import { NextRequest, NextResponse } from "next/server";
import { forwardAuthorized, setTokenCookies } from "../../../../lib/session";

const KINDS = new Set(["posts", "stories", "comments"]);

export async function GET(request: NextRequest, context: { params: Promise<{ kind: string }> }): Promise<NextResponse> {
  const { kind } = await context.params;
  if (!KINDS.has(kind)) return NextResponse.json({ message: "Type de contenu inconnu." }, { status: 400 });
  const result = await forwardAuthorized(request, `/posts/moderation/${kind}`, request.nextUrl.search);
  if (result.tokens) setTokenCookies(result.response, result.tokens);
  return result.response;
}
