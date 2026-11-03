import type { Metadata } from "next";
import { Barlow_Condensed, Poppins } from "next/font/google";
import { cookies } from "next/headers";
import type { ReactNode } from "react";
import { PSEUDO_COOKIE } from "../lib/session";
import RegieHeader from "./RegieHeader";
import "./globals.css";

const barlow = Barlow_Condensed({ subsets: ["latin"], weight: ["600", "700"], variable: "--font-barlow" });
const poppins = Poppins({ subsets: ["latin"], weight: ["400", "500", "600"], variable: "--font-poppins" });

export const metadata: Metadata = {
  title: "Régie Arène",
  description: "Pilotage des batailles en direct : manches, votes, moments, incidents.",
};

export default async function RootLayout({ children }: { children: ReactNode }) {
  const store = await cookies();
  const rawPseudo = store.get(PSEUDO_COOKIE)?.value;
  const pseudo = rawPseudo ? decodeURIComponent(rawPseudo) : undefined;
  return (
    <html lang="fr" className={`${barlow.variable} ${poppins.variable}`}>
      <body><div className="page-shell"><RegieHeader pseudo={pseudo} /><div className={pseudo ? "main-shell" : "main-shell main-shell-full"}>{children}</div></div></body>
    </html>
  );
}
