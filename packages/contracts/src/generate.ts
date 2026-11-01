import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { enums, ephemeralEnvelope, events, officialEnvelope, sourceEnvelope, type EventSpec, type FieldKind } from "./schema.ts";

/** Racine du dépôt (les chemins de sortie lui sont relatifs). */
export const repoRoot = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "..");

export const outputs = {
  ts: "packages/contracts/src/events.generated.ts",
  dart: "apps/mobile/lib/contracts/events.g.dart",
  csharp: "apps/arena/Assets/Arena/Scripts/Contracts/ArenaEvents.g.cs",
} as const;

const banner = [
  "Généré par packages/contracts depuis src/schema.ts : ne pas modifier à la main.",
  "Pour régénérer : pnpm --filter @arene/contracts generate",
];

interface Entry {
  type: string;
  name: string;
  spec: EventSpec;
  envelope: "battle" | "source" | "ephemeral";
  fields: [string, FieldKind][];
}

export function pascal(snake: string): string {
  return snake
    .toLowerCase()
    .split("_")
    .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
    .join("");
}

export function camel(snake: string): string {
  const name = pascal(snake);
  return name.charAt(0).toLowerCase() + name.slice(1);
}

function entries(): Entry[] {
  return Object.entries(events).map(([type, spec]) => {
    const envelopeType =
      ("envelope" in spec ? spec.envelope : undefined) ?? (spec.official ? "battle" : "ephemeral");
    const envelope =
      envelopeType === "source" ? sourceEnvelope : envelopeType === "battle" && spec.official ? officialEnvelope : ephemeralEnvelope;
    return {
      type,
      name: pascal(type),
      spec,
      envelope: envelopeType,
      fields: [...Object.entries(envelope), ...Object.entries(spec.fields)] as [string, FieldKind][],
    };
  });
}

/** Contenu attendu de chaque fichier généré, indexé par chemin relatif au dépôt. */
export function generateAll(): Map<string, string> {
  const list = entries();
  return new Map([
    [outputs.ts, typescript(list)],
    [outputs.dart, dart(list)],
    [outputs.csharp, csharp(list)],
  ]);
}

function typescript(list: Entry[]): string {
  const kind = (k: FieldKind): string =>
    typeof k === "object"
      ? k.enum
      : { int: "number", string: "string", bool: "boolean", timestamp: "string", "string[]": "readonly string[]" }[k];
  const union = (name: string, members: string[]) => [`export type ${name} =`, ...members.map((m) => `  | ${m}`)].join("\n") + ";";

  const out = [...banner.map((line) => `// ${line}`), ""];
  for (const [name, values] of Object.entries(enums)) {
    out.push(`export type ${name} = ${values.map((v) => JSON.stringify(v)).join(" | ")};`);
  }
  out.push("");
  for (const e of list) {
    out.push(`/** ${e.spec.description} */`, `export interface ${e.name} {`, `  readonly type: ${JSON.stringify(e.type)};`);
    for (const [field, k] of e.fields) out.push(`  readonly ${field}: ${kind(k)};`);
    out.push("}", "");
  }
  out.push(union("OfficialEvent", list.filter((e) => e.envelope === "battle" && e.spec.official).map((e) => e.name)), "");
  out.push(union("VerdictEvent", list.filter((e) => e.envelope === "source").map((e) => e.name)), "");
  out.push(union("EphemeralEvent", list.filter((e) => e.envelope === "ephemeral").map((e) => e.name)), "");
  out.push("export type ArenaEvent = OfficialEvent | VerdictEvent | EphemeralEvent;", "");
  out.push('export type ArenaEventType = ArenaEvent["type"];', "");
  return out.join("\n");
}

function dart(list: Entry[]): string {
  const type = (k: FieldKind): string =>
    typeof k === "object"
      ? k.enum
      : { int: "int", string: "String", bool: "bool", timestamp: "DateTime", "string[]": "List<String>" }[k];
  const read = (field: string, k: FieldKind): string => {
    const raw = `json['${field}']`;
    if (typeof k === "object") return `${k.enum}.parse(${raw} as String)`;
    switch (k) {
      case "int":
        return `${raw} as int`;
      case "string":
        return `${raw} as String`;
      case "bool":
        return `${raw} as bool`;
      case "timestamp":
        return `DateTime.parse(${raw} as String)`;
      case "string[]":
        return `(${raw} as List<dynamic>).cast<String>()`;
    }
  };
  const inherited = (envelope: Entry["envelope"], official: boolean) =>
    envelope === "source"
      ? ["sourceType", "sourceId", "seq", "at"]
      : envelope === "battle"
        ? official
          ? ["battleId", "seq", "at"]
          : ["battleId", "at"]
        : ["battleId", "at"];

  const out = [...banner.map((line) => `// ${line}`), "", ""];
  for (const [name, values] of Object.entries(enums)) {
    out.push(`enum ${name} {`);
    values.forEach((v, i) => out.push(`  ${camel(v)}('${v}')${i === values.length - 1 ? ";" : ","}`));
    out.push(
      "",
      `  const ${name}(this.value);`,
      "",
      "  /// Valeur telle qu'elle circule en JSON.",
      "  final String value;",
      "",
      `  static ${name} parse(String value) => values.firstWhere(`,
      "        (e) => e.value == value,",
      "        orElse: () => throw FormatException('" + name + " inconnu : $value'),",
      "      );",
      "}",
      "",
    );
  }

  out.push(
    "/// Événement envoyé par le serveur. Les officiels portent un numéro `seq`.",
    "sealed class ArenaEvent {",
    "  const ArenaEvent({required this.at});",
    "",
    "  /// Heure de l'horloge du serveur.",
    "  final DateTime at;",
    "",
    "  String get type;",
    "",
    "  static ArenaEvent fromJson(Map<String, dynamic> json) => switch (json['type']) {",
    ...list.map((e) => `        '${e.type}' => ${e.name}.fromJson(json),`),
    "        final unknown => throw FormatException('Événement inconnu : $unknown'),",
    "      };",
    "}",
    "",
    "/// Événement officiel : numéroté et enregistré. Un trou dans les numéros impose une resynchronisation.",
    "sealed class OfficialEvent extends ArenaEvent {",
    "  const OfficialEvent({required this.battleId, required super.at, required this.seq});",
    "",
    "  final String battleId;",
    "",
    "  final int seq;",
    "}",
    "",
    "/// Événement officiel rattaché à une source (duel ou bataille).",
    "sealed class VerdictEvent extends ArenaEvent {",
    "  const VerdictEvent({required this.sourceType, required this.sourceId, required super.at, required this.seq});",
    "",
    "  final VerdictSource sourceType;",
    "  final String sourceId;",
    "  final int seq;",
    "}",
    "",
    "/// Événement éphémère : sans numéro, jamais enregistré.",
    "sealed class EphemeralEvent extends ArenaEvent {",
    "  const EphemeralEvent({required this.battleId, required super.at});",
    "",
    "  final String battleId;",
    "}",
    "",
  );

  for (const e of list) {
    const base = e.envelope === "source" ? "VerdictEvent" : e.spec.official ? "OfficialEvent" : "EphemeralEvent";
    const inheritedFields = inherited(e.envelope, e.spec.official);
    const own = e.fields.filter(([field]) => !inheritedFields.includes(field));
    const params = [...inheritedFields.map((f) => `required super.${f}`), ...own.map(([f]) => `required this.${f}`)];
    out.push(
      `/// ${e.spec.description}`,
      `final class ${e.name} extends ${base} {`,
      `  const ${e.name}({`,
      ...params.map((p) => `    ${p},`),
      "  });",
      "",
      `  factory ${e.name}.fromJson(Map<String, dynamic> json) => ${e.name}(`,
      ...e.fields.map(([f, k]) => `        ${f}: ${read(f, k)},`),
      "      );",
      "",
      "  @override",
      `  String get type => '${e.type}';`,
    );
    if (own.length > 0) out.push("");
    for (const [f, k] of own) out.push(`  final ${type(k)} ${f};`);
    out.push("}", "");
  }
  return out.join("\n");
}

function csharp(list: Entry[]): string {
  const type = (k: FieldKind): string =>
    typeof k === "object" ? "string" : { int: "int", string: "string", bool: "bool", timestamp: "string", "string[]": "string[]" }[k];
  const envelopeFields = new Set([...Object.keys(officialEnvelope), ...Object.keys(sourceEnvelope), ...Object.keys(ephemeralEnvelope)]);

  const out = [...banner.map((line) => `// ${line}`), "using System;", "using UnityEngine;", "", "namespace Arene.Contracts", "{"];
  for (const [name, values] of Object.entries(enums)) {
    out.push(`    /// <summary>Valeurs possibles de ${name} (chaînes, comme en JSON).</summary>`, `    public static class ${name}`, "    {");
    for (const v of values) out.push(`        public const string ${pascal(v)} = "${v}";`);
    out.push("    }", "");
  }
  out.push(
    "    /// <summary>En-tête commun. seq vaut 0 pour un événement éphémère ; at est l'heure du serveur (ISO 8601).</summary>",
    "    [Serializable]",
    "    public class ArenaEvent",
    "    {",
    "        public string type;",
    "        public string battleId;",
    "        public string sourceType;",
    "        public string sourceId;",
    "        public int seq;",
    "        public string at;",
    "    }",
    "",
  );
  for (const e of list) {
    out.push(`    /// <summary>${e.spec.description}</summary>`, "    [Serializable]", `    public class ${e.name} : ArenaEvent`, "    {");
    out.push(`        public const string Type = "${e.type}";`);
    for (const [f, k] of e.fields) if (!envelopeFields.has(f)) out.push(`        public ${type(k)} ${f};`);
    out.push("    }", "");
  }
  out.push(
    "    public static class ArenaEvents",
    "    {",
    "        /// <summary>Lit un événement JSON et renvoie sa classe précise, ou l'en-tête seul si le type est inconnu.</summary>",
    "        public static ArenaEvent Parse(string json)",
    "        {",
    "            var header = JsonUtility.FromJson<ArenaEvent>(json);",
    "            switch (header.type)",
    "            {",
    ...list.map((e) => `                case ${e.name}.Type: return JsonUtility.FromJson<${e.name}>(json);`),
    "                default: return header;",
    "            }",
    "        }",
    "",
    "        /// <summary>Vrai pour un événement officiel (numéroté et enregistré).</summary>",
    "        public static bool IsOfficial(string type)",
    "        {",
    "            switch (type)",
    "            {",
    ...list.filter((e) => e.spec.official).map((e) => `                case ${e.name}.Type:`),
    "                    return true;",
    "                default:",
    "                    return false;",
    "            }",
    "        }",
    "    }",
    "}",
    "",
  );
  return out.join("\n");
}
