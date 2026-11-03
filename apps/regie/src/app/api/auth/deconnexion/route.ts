import { NextRequest, NextResponse } from "next/server";
import { apiUrl, clearAuthCookies, REFRESH_COOKIE, validOrigin } from "../../../../lib/session";

export async function POST(request: NextRequest) {
  if (!validOrigin(request)) return NextResponse.json({ message: "Origine refusée." }, { status: 403 });
  const refreshToken = request.cookies.get(REFRESH_COOKIE)?.value;
  if (refreshToken) {
    await fetch(apiUrl("/auth/deconnexion"), {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ refreshToken }),
      cache: "no-store",
    }).catch(() => undefined);
  }
  const response = NextResponse.json({ message: "Déconnexion effectuée." });
  clearAuthCookies(response);
  return response;
}
