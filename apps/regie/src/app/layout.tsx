import type { Metadata } from "next";
import type { ReactNode } from "react";
import RegieHeader from "./RegieHeader";
import "./globals.css";

export const metadata: Metadata = {
  title: "Régie Arène",
  description: "Pilotage des batailles en direct : manches, votes, moments, incidents.",
};

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="fr">
      <body><RegieHeader /><main>{children}</main></body>
    </html>
  );
}
