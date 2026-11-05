import {
  Global,
  BadRequestException,
  Inject,
  Injectable,
  Module,
  ValidationPipe,
  type DynamicModule,
  type INestApplication,
  type OnApplicationShutdown,
} from "@nestjs/common";
import type { Pool } from "pg";
import { enums, events } from "@arene/contracts";
import { DocumentBuilder, SwaggerModule, type OpenAPIObject, type SchemaObject } from "@nestjs/swagger";
import { BattleModule } from "./battle/battle.module.ts";
import { CLOCK, systemClock, type Clock } from "./clock.ts";
import { CONFIG, type AppConfig } from "./config.ts";
import { createPool, DB_POOL } from "./db/database.ts";
import { AuthModule } from "./auth/auth.module.ts";
import { RuleViolationFilter } from "./rule-violation.filter.ts";
import { InMemoryRateLimitStore, RATE_LIMIT_STORE, RedisRateLimitStore, type RateLimitStore } from "./rate-limit.ts";
import { ProfilesModule } from "./profiles/profiles.module.ts";
import { MediaModule } from "./media/media.module.ts";
import { PostsModule } from "./posts/posts.module.ts";
import { DuelsModule } from "./duels/duels.module.ts";
import { FeedModule } from "./feed/feed.module.ts";
import { GloryModule } from "./glory/glory.module.ts";
import { ChallengesModule } from "./challenges/challenges.module.ts";
import { SeasonsModule } from "./seasons/seasons.module.ts";
import { VerdictModule } from "./verdict/verdict.module.ts";
import { WalletModule } from "./wallet/wallet.module.ts";
import { NotificationsModule } from "./notifications/notifications.module.ts";
import { ModerationModule } from "./moderation/moderation.module.ts";
import { SearchModule } from "./search/search.module.ts";

@Injectable()
class PoolShutdown implements OnApplicationShutdown {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async onApplicationShutdown(): Promise<void> {
    await this.pool.end();
  }
}

@Injectable()
class RateLimitShutdown implements OnApplicationShutdown {
  private readonly store: RateLimitStore;

  constructor(@Inject(RATE_LIMIT_STORE) store: RateLimitStore) {
    this.store = store;
  }

  async onApplicationShutdown(): Promise<void> {
    await this.store.close?.();
  }
}

@Global()
@Module({})
class CoreModule {
  static register(config: AppConfig, clock: Clock = systemClock): DynamicModule {
    return {
      module: CoreModule,
      global: true,
      providers: [
        { provide: CONFIG, useValue: config },
        { provide: CLOCK, useValue: clock },
        { provide: DB_POOL, useFactory: () => createPool(config) },
        {
          provide: RATE_LIMIT_STORE,
          useFactory: () =>
            config.nodeEnv === "test" ? new InMemoryRateLimitStore() : new RedisRateLimitStore(config.redisUrl),
        },
        PoolShutdown,
        RateLimitShutdown,
      ],
      exports: [CONFIG, CLOCK, DB_POOL, RATE_LIMIT_STORE],
    };
  }
}

@Module({})
export class AppModule {
  /** La configuration et l'horloge sont passées de l'extérieur : les tests y mettent les leurs. */
  static register(config: AppConfig, clock: Clock = systemClock): DynamicModule {
    return {
      module: AppModule,
      imports: [
        CoreModule.register(config, clock),
        AuthModule,
        ProfilesModule,
        MediaModule,
        PostsModule,
        DuelsModule,
        FeedModule,
        BattleModule,
        GloryModule,
        ChallengesModule,
        SeasonsModule,
        VerdictModule,
        WalletModule,
        NotificationsModule,
        ModerationModule,
        SearchModule,
      ],
    };
  }
}

/** Réglages communs au serveur et aux tests : validation des requêtes, erreurs du règlement en 409. */
export function configureApp(app: INestApplication): void {
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
      exceptionFactory: () => new BadRequestException("Les données envoyées sont invalides."),
    }),
  );
  app.useGlobalFilters(new RuleViolationFilter());
}

export function createOpenApiDocument(app: INestApplication): OpenAPIObject {
  const options = new DocumentBuilder()
    .setTitle("API Arène")
    .setDescription("Contrat REST de l’application Arène. Les événements Socket.IO sont définis dans @arene/contracts.")
    .setVersion("1.0.0")
    .addBearerAuth()
    .build();
  const document = SwaggerModule.createDocument(app, options);
  document.components ??= {};
  document.components.schemas ??= {};
  Object.assign(document.components.schemas, {
    HttpError: {
      type: "object",
      properties: {
        statusCode: { type: "integer", description: "Code de statut HTTP." },
        message: { type: "string", description: "Message d’erreur en français." },
        error: { type: "string" },
      },
      required: ["statusCode", "message"],
    },
    RuleViolationError: {
      type: "object",
      properties: {
        code: { type: "string" },
        message: { type: "string" },
      },
      required: ["code", "message"],
    },
    HttpErrorMessage: {
      type: "object",
      description: "Détail de validation pouvant être associé à une erreur.",
      properties: {
        field: { type: "string" },
        message: { type: "string" },
      },
      required: ["field", "message"],
    },
  });
  const eventSchemas: Record<string, SchemaObject> = {};
  for (const name of Object.keys(events) as Array<keyof typeof events>) {
    const event = events[name];
    if (!event.official) continue;
    const properties: Record<string, SchemaObject> = {
      type: { type: "string", enum: [name] },
      battleId: { type: "string", format: "uuid" },
      seq: { type: "integer", minimum: 1 },
      at: { type: "string", format: "date-time" },
    };
    for (const [field, kind] of Object.entries(event.fields)) properties[field] = eventFieldSchema(kind);
    eventSchemas[name] = {
      type: "object",
      description: event.description,
      properties,
      required: Object.keys(properties),
    };
  }
  Object.assign(document.components.schemas, eventSchemas, {
    OfficialEvent: {
      description: "Événement officiel, numéroté et enregistré dans le journal de la bataille.",
      oneOf: Object.keys(eventSchemas).map((name) => ({ $ref: `#/components/schemas/${name}` })),
      discriminator: { propertyName: "type" },
    },
  });
  for (const [path, pathItem] of Object.entries(document.paths)) {
    for (const [method, operation] of Object.entries(pathItem)) {
      if (!operation || typeof operation !== "object" || !("responses" in operation)) continue;
      const responses = operation.responses as Record<string, { description?: string; content?: unknown }>;
      for (const [status, description] of Object.entries({ "400": "Requête invalide.", "401": "Authentification requise ou jeton invalide.", "403": "Accès interdit.", "404": "Ressource introuvable.", "429": "Trop de requêtes.", "500": "Erreur serveur inattendue." })) {
        const applicable =
          status === "400" ? Boolean(operation.requestBody || Object.keys(operation.parameters ?? {}).length) :
          status === "401" ? Boolean(operation.security?.length) || path.startsWith("/auth/") :
          status === "403" ? Boolean(operation.security?.length) :
          status === "404" ? path.includes("{id}") :
          status === "429" ? path.startsWith("/auth/") || path.startsWith("/moi/securite") || path.endsWith("/follow") :
          status === "500";
        if (applicable && !responses[status]) {
          responses[status] = {
            description,
            content: { "application/json": { schema: { $ref: `#/components/schemas/${status === "409" ? "RuleViolationError" : "HttpError"}` } } },
          };
        }
      }
      if (path.startsWith("/battles/") && !path.endsWith("/events") && !responses["409"]) {
        responses["409"] = {
          description: "La commande est refusée par le règlement de la bataille.",
          content: { "application/json": { schema: { $ref: "#/components/schemas/RuleViolationError" } } },
        };
      }
      if (path === "/battles/{id}/events" && method === "get") {
        setResponseSchema(responses["200"], {
          type: "array",
          items: { $ref: "#/components/schemas/OfficialEvent" },
        });
      } else if (
        (operation.operationId === "BattlesController_triggerMoment" ||
          operation.operationId === "BattlesController_confirmGift") &&
        responses["201"]
      ) {
        setResponseSchema(responses["201"], { $ref: "#/components/schemas/OfficialEvent" });
      }
      for (const [status, response] of Object.entries(responses)) {
        if (response.description) continue;
        response.description = status === "204" ? "La commande a réussi ; aucun contenu n’est renvoyé." : "Réponse documentée par le schéma de l’opération.";
      }
    }
  }
  return document;
}

function eventFieldSchema(kind: unknown): SchemaObject {
  if (kind === "int") return { type: "integer" };
  if (kind === "string") return { type: "string" };
  if (kind === "bool") return { type: "boolean" };
  if (kind === "timestamp") return { type: "string", format: "date-time" };
  if (kind === "string[]") return { type: "array", items: { type: "string" } };
  if (kind && typeof kind === "object" && "enum" in kind && typeof kind.enum === "string" && kind.enum in enums) {
    const values = enums[kind.enum as keyof typeof enums];
    return { type: "string", enum: [...values] };
  }
  throw new Error(`Type de champ d’événement OpenAPI inconnu : ${String(kind)}`);
}

function setResponseSchema(
  response: { content?: unknown } | undefined,
  schema: SchemaObject | { $ref: string },
): void {
  if (!response) return;
  response.content = { "application/json": { schema } };
}
