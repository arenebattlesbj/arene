import { readFile, writeFile } from "node:fs/promises";

const pubspecPath = new URL("../../mobile/lib/core/network/generated/pubspec.yaml", import.meta.url);
const analysisOptionsPath = new URL("../../mobile/lib/core/network/generated/analysis_options.yaml", import.meta.url);
const original = await readFile(pubspecPath, "utf8");
const generatedSdkConstraint = "sdk: '>=3.5.0 <4.0.0'";
const projectSdkConstraint = "sdk: '>=3.13.7 <4.0.0'";

if (!original.includes(projectSdkConstraint)) {
  if (!original.includes(generatedSdkConstraint)) {
    throw new Error("La contrainte SDK du client généré a changé ; vérifie le nouveau format avant de l’adapter.");
  }
  await writeFile(pubspecPath, original.replace(generatedSdkConstraint, projectSdkConstraint));
}

const analysisOptions = await readFile(analysisOptionsPath, "utf8");
const generatedLintMarker = "    deprecated_member_use_from_same_package: ignore";
const generatedLintOverrides = [
  generatedLintMarker,
  "    strict_raw_type: ignore",
  "    unused_import: ignore",
].join("\n");
if (!analysisOptions.includes("    strict_raw_type: ignore")) {
  if (!analysisOptions.includes(generatedLintMarker)) {
    throw new Error("Les options d’analyse du client généré ont changé ; vérifie les règles avant de les adapter.");
  }
  await writeFile(analysisOptionsPath, analysisOptions.replace(generatedLintMarker, generatedLintOverrides));
}
