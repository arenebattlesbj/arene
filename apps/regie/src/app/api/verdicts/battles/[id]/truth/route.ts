import { NextRequest, NextResponse } from "next/server";

export async function POST(request: NextRequest, context: { params: Promise<{ id: string }> }) {
  const { id } = await context.params;
  if (!/^[\da-f-]{36}$/iu.test(id)) {
    return NextResponse.json({ message: "Identifiant de bataille invalide." }, { status: 400 });
  }
  const headers = new Headers();
  const authorization = request.headers.get("authorization");
  if (authorization) headers.set("authorization", authorization);

  let response: Response;
  try {
    response = await fetch(
      new URL(`/verdicts/battles/${encodeURIComponent(id)}/truth`, process.env.ARENE_API_URL ?? "http://localhost:3000"),
      { method: "POST", headers, cache: "no-store" },
    );
  } catch {
    return NextResponse.json({ message: "L’API Arène est momentanément indisponible." }, { status: 502 });
  }
  return new NextResponse(response.body, {
    status: response.status,
    headers: response.headers.get("content-type")
      ? { "content-type": response.headers.get("content-type")! }
      : undefined,
  });
}
