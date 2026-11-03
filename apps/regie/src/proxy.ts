import { NextRequest, NextResponse } from "next/server";
import { ACCESS_COOKIE } from "./lib/session";

export function proxy(request: NextRequest) {
  const { pathname } = request.nextUrl;
  if (pathname === "/connexion" || pathname.startsWith("/_next") || pathname.startsWith("/favicon") || pathname.startsWith("/api/auth/")) {
    return NextResponse.next();
  }
  if (!request.cookies.get(ACCESS_COOKIE)?.value) {
    if (pathname.startsWith("/api/")) return NextResponse.json({ message: "Session requise." }, { status: 401 });
    return NextResponse.redirect(new URL("/connexion", request.url));
  }
  return NextResponse.next();
}

// Les images publiques (logo, décor de connexion) restent accessibles sans session.
export const config = { matcher: ["/((?!_next/static|_next/image|favicon.ico|images/).*)"] };
