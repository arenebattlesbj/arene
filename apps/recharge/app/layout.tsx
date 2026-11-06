import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Recharge Arène",
  description: "Recharge tes crédits Arène avec Mobile Money.",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="fr">
      <body>{children}</body>
    </html>
  );
}
