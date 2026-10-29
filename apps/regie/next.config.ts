import type { NextConfig } from "next";

const config: NextConfig = {
  // Les contrats d'événements sont publiés en TypeScript source dans l'espace de travail.
  transpilePackages: ["@arene/contracts"],
};

export default config;
