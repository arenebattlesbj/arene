import assert from "node:assert/strict";
import { test } from "node:test";
import { NestFactory } from "@nestjs/core";
import { AppModule, configureApp, createOpenApiDocument } from "./app.module.ts";
import { loadConfig, type AppConfig } from "./config.ts";

const config: AppConfig = {
  port: 0,
  databaseUrl: "postgres://arene:arene@localhost:5435/arene",
  databaseSchema: "public",
  redisUrl: "redis://localhost:6379",
  regieToken: "",
  devIdentity: false,
  tickMs: 0,
  nodeEnv: "test",
  jwtSecret: "test-key-not-used",
  googleClientIds: [],
  facebookAppId: "",
  facebookAppSecret: "",
};

test("le contrat OpenAPI décrit les routes, les DTO, l’authentification et les erreurs", async () => {
  const app = await NestFactory.create(AppModule.register(config), { logger: false });
  configureApp(app);
  await app.init();

  try {
    const document = createOpenApiDocument(app);
    const login = document.paths["/auth/connexion"]?.post;
    assert.ok(login);
    assert.ok(login.requestBody && "content" in login.requestBody);
    const loginSchemaReference = login.requestBody.content["application/json"]?.schema;
    assert.ok(loginSchemaReference && "$ref" in loginSchemaReference);

    const loginSchema = document.components?.schemas?.LoginDto;
    assert.ok(loginSchema && "properties" in loginSchema);
    assert.ok(loginSchema.properties);
    assert.ok("identifier" in loginSchema.properties);
    assert.ok("deviceKey" in loginSchema.properties);
    assert.ok("401" in login.responses);
    assert.ok("429" in login.responses);

    const battleCommand = document.paths["/battles/{id}/start"]?.post;
    assert.ok(battleCommand?.security?.some((requirement) => "bearer" in requirement));
    assert.ok("409" in (battleCommand?.responses ?? {}));
    assert.ok(document.paths["/battles"]?.get?.security?.some((requirement) => "bearer" in requirement));

    const battleVideoToken = document.paths["/battles/{id}/video-token"]?.post;
    assert.ok(battleVideoToken?.security?.some((requirement) => "bearer" in requirement));
    assert.ok("403" in (battleVideoToken?.responses ?? {}));
    assert.ok("409" in (battleVideoToken?.responses ?? {}));
    assert.ok("503" in (battleVideoToken?.responses ?? {}));
    const battleVideoTokenSchema = document.components?.schemas?.BattleVideoTokenResponse;
    assert.ok(battleVideoTokenSchema && "properties" in battleVideoTokenSchema && battleVideoTokenSchema.properties);
    assert.ok("token" in battleVideoTokenSchema.properties);
    assert.ok(!("appCertificate" in battleVideoTokenSchema.properties));

    const giftSend = document.paths["/battles/{id}/gifts/send"]?.post;
    assert.ok(giftSend?.security?.some((requirement) => "bearer" in requirement));
    assert.ok("400" in (giftSend?.responses ?? {}));
    assert.ok("403" in (giftSend?.responses ?? {}));
    assert.ok("409" in (giftSend?.responses ?? {}));
    assert.ok("503" in (giftSend?.responses ?? {}));
    const giftSendDto = document.components?.schemas?.GiftSendDto;
    assert.ok(giftSendDto && "properties" in giftSendDto && giftSendDto.properties);
    assert.ok("giftId" in giftSendDto.properties);
    assert.ok("side" in giftSendDto.properties);
    assert.ok("idempotencyKey" in giftSendDto.properties);
    const giftSendResponse = document.components?.schemas?.GiftSendResponse;
    assert.ok(giftSendResponse && "properties" in giftSendResponse && giftSendResponse.properties);
    assert.ok("transaction" in giftSendResponse.properties);
    assert.ok("energyGain" in giftSendResponse.properties);

    const events = document.paths["/battles/{id}/events"]?.get;
    const eventsResponse = events?.responses["200"];
    assert.ok(eventsResponse && "content" in eventsResponse);
    const officialEventSchema = document.components?.schemas?.OfficialEvent;
    assert.ok(officialEventSchema && "oneOf" in officialEventSchema);
    assert.ok(officialEventSchema.oneOf?.some((schema) => "$ref" in schema && schema.$ref.endsWith("/ROUND_REVEALED")));
    assert.ok("HttpError" in (document.components?.schemas ?? {}));
    assert.ok("RuleViolationError" in (document.components?.schemas ?? {}));

    const profile = document.paths["/profiles/{id}"]?.get;
    assert.ok(profile?.security?.some((requirement) => "bearer" in requirement));
    const profileSchema = document.components?.schemas?.ProfileResponse;
    assert.ok(profileSchema && "properties" in profileSchema && profileSchema.properties);
    assert.ok("presentation" in profileSchema.properties);
    assert.ok("verified" in profileSchema.properties);
    assert.ok(document.paths["/profiles/{id}/followers"]?.get);
    assert.ok(document.paths["/profiles/{id}/follow"]?.post);

    const mediaUpload = document.paths["/media/uploads"]?.post;
    assert.ok(mediaUpload?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(mediaUpload?.parameters?.some((parameter) => "name" in parameter && parameter.name === "idempotency-key"));
    assert.ok(document.paths["/media/{id}/complete"]?.post);
    assert.ok(document.paths["/media/{id}"]?.get);
    assert.ok(document.paths["/media/{id}/moderation-preview"]?.get);
    const moderationPreviewSchema = document.components?.schemas?.ModerationPreviewResponse;
    assert.ok(moderationPreviewSchema && "properties" in moderationPreviewSchema && moderationPreviewSchema.properties);
    assert.ok("mediaType" in moderationPreviewSchema.properties);
    assert.ok(document.paths["/media/{id}/moderation"]?.post);

    const createPost = document.paths["/posts"]?.post;
    assert.ok(createPost?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(createPost?.parameters?.some((parameter) => "name" in parameter && parameter.name === "idempotency-key"));
    assert.ok(document.paths["/posts/{id}/like"]?.post);
    assert.ok(document.paths["/posts/{id}/comments"]?.get);
    assert.ok(document.paths["/posts/saved"]?.get);
    assert.ok(document.paths["/stories"]?.get);
    assert.ok(document.paths["/stories/{id}/view"]?.post);
    assert.ok(document.paths["/stories/{id}/reactions"]?.post);
    const storyReactionDto = document.components?.schemas?.StoryReactionDto;
    assert.ok(storyReactionDto && "properties" in storyReactionDto && storyReactionDto.properties);
    const reaction = storyReactionDto.properties.reaction;
    assert.ok(reaction && "type" in reaction && reaction.type === "string");
    assert.ok("description" in reaction && reaction.description?.includes("👏, ❤️, 😂, 🔥"));
    assert.ok(!("enum" in reaction));
    assert.ok(document.paths["/posts/moderation/{kind}"]?.get?.security?.some((requirement) => "bearer" in requirement));

    assert.ok(document.paths["/duels"]?.get);
    assert.ok(document.paths["/duels/{id}"]?.get);
    assert.ok(document.paths["/duels/{id}/votes"]?.post);
    assert.ok(document.paths["/duels/{id}/pronostics"]?.post);
    assert.ok(document.paths["/duels"]?.post);
    assert.equal(document.paths["/feed"]?.get?.security, undefined);
    assert.equal(document.paths["/duels"]?.get?.security, undefined);
    assert.equal(document.paths["/duels/{id}"]?.get?.security, undefined);
    assert.ok(document.paths["/feed"]?.get?.parameters?.some((parameter) =>
      "name" in parameter && parameter.name === "cursor"));
    assert.ok(document.paths["/duels"]?.get?.parameters?.some((parameter) =>
      "name" in parameter && parameter.name === "cursor"));
    assert.ok(document.paths["/feed"]?.get?.responses["401"]);
    assert.ok(document.paths["/duels"]?.get?.responses["401"]);
    assert.ok(document.paths["/duels/{id}"]?.get?.responses["401"]);
    assert.ok(document.paths["/duels/{id}/votes"]?.post?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(document.paths["/duels/{id}/pronostics"]?.post?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(document.paths["/regie/campagnes"]?.get?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(document.paths["/regie/campagnes"]?.post?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(document.paths["/regie/campagnes"]?.patch?.security?.some((requirement) => "bearer" in requirement));

    const gloryProfile = document.paths["/glory/profile"]?.get;
    assert.ok(gloryProfile?.security?.some((requirement) => "bearer" in requirement));
    assert.ok("401" in (gloryProfile?.responses ?? {}));
    assert.ok(document.paths["/glory/titles"]?.get?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(document.paths["/glory/title"]?.patch?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(document.paths["/glory/jury/invitations/{invitationId}"]?.post?.security?.some((requirement) => "bearer" in requirement));
    assert.ok("400" in (document.paths["/glory/title"]?.patch?.responses ?? {}));
    assert.ok("404" in (document.paths["/glory/title"]?.patch?.responses ?? {}));
    assert.ok("409" in (document.paths["/glory/jury/invitations/{invitationId}"]?.post?.responses ?? {}));
    const selectTitle = document.components?.schemas?.SelectTitleDto;
    assert.ok(selectTitle && "properties" in selectTitle && selectTitle.properties);
    assert.ok("titleCode" in selectTitle.properties);

    const dailyChallenges = document.paths["/challenges/daily"]?.get;
    assert.ok(dailyChallenges?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(document.paths["/challenges/active"]?.get);
    assert.ok(document.paths["/challenges/{id}/submissions"]?.post?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(document.paths["/challenges/{id}/votes"]?.post);
    assert.ok(document.paths["/challenges/{id}/winners"]?.get);
    assert.ok(document.paths["/challenges/camps/{weekStart}"]?.get);
    assert.ok(document.paths["/challenges/camps/{weekStart}/join"]?.post);
    assert.ok(document.paths["/challenges/shares/open"]?.post);
    assert.ok(document.paths["/regie/challenges"]?.post?.security?.some((requirement) => "bearer" in requirement));

    const season = document.paths["/seasons/{id}"]?.get;
    assert.ok(season?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(document.paths["/seasons/{id}/matches"]?.get);
    assert.ok(document.paths["/seasons/{id}/tribes"]?.get);
    assert.ok(document.paths["/seasons/{id}/credits"]?.get);
    assert.ok(document.paths["/regie/seasons"]?.post?.security?.some((requirement) => "bearer" in requirement));
    const verdict = document.paths["/verdicts/{id}"]?.get;
    assert.ok(verdict?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(verdict?.responses["200"]);
    assert.ok(verdict?.responses["400"]);
    assert.ok(verdict?.responses["401"]);
    assert.ok(verdict?.responses["404"]);
    const verdictResync = document.paths["/verdicts/source/{sourceType}/{sourceId}"]?.get;
    assert.ok(verdictResync?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(verdictResync?.responses["200"]);
    assert.ok(document.paths["/verdicts/battles/{battleId}/truth"]?.post?.security?.some((requirement) => "bearer" in requirement));

    const wallet = document.paths["/wallet"]?.get;
    assert.ok(wallet?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(wallet?.responses["200"]);
    assert.ok(wallet?.responses["401"]);
    assert.ok(document.components?.schemas?.WalletControllerResponse);
    const walletHistory = document.paths["/wallet/transactions"]?.get;
    assert.ok(walletHistory?.responses["200"]);
    assert.ok(walletHistory?.responses["400"]);
    assert.ok(document.components?.schemas?.WalletHistoryResponse);
    const giftPurchase = document.paths["/wallet/gifts"]?.post;
    assert.ok(giftPurchase?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(giftPurchase?.responses["200"]);
    assert.ok(giftPurchase?.responses["400"]);
    assert.ok(giftPurchase?.responses["403"]);
    assert.ok(giftPurchase?.responses["409"]);
    assert.ok(document.components?.schemas?.GiftPurchaseResponse);
    const giftPurchaseSchema = document.components?.schemas?.GiftPurchaseDto;
    assert.ok(giftPurchaseSchema && "properties" in giftPurchaseSchema && giftPurchaseSchema.properties);
    assert.ok("giftId" in giftPurchaseSchema.properties);
    assert.ok("idempotencyKey" in giftPurchaseSchema.properties);
    const googlePlayRecharge = document.paths["/wallet/recharges/google-play"]?.post;
    assert.ok(googlePlayRecharge?.security?.some((requirement) => "bearer" in requirement));
    assert.ok(googlePlayRecharge?.responses["200"]);
    assert.ok(googlePlayRecharge?.responses["400"]);
    assert.ok(googlePlayRecharge?.responses["403"]);
    assert.ok(googlePlayRecharge?.responses["409"]);
    assert.ok(googlePlayRecharge?.responses["503"]);
    assert.ok(document.components?.schemas?.GooglePlayRechargeResponse);
    const googlePlayRechargeSchema = document.components?.schemas?.GooglePlayRechargeDto;
    assert.ok(
      googlePlayRechargeSchema &&
        "properties" in googlePlayRechargeSchema &&
        googlePlayRechargeSchema.properties,
    );
    assert.ok("packId" in googlePlayRechargeSchema.properties);
    assert.ok("purchaseToken" in googlePlayRechargeSchema.properties);
    const purchaseTokenSchema = googlePlayRechargeSchema.properties.purchaseToken;
    assert.ok(purchaseTokenSchema && !("$ref" in purchaseTokenSchema));
    assert.equal(purchaseTokenSchema.writeOnly, true);
  } finally {
    await app.close();
  }
});

test("l’authentification du public Agora est désactivée sauf activation explicite", () => {
  const disabled = loadConfig({ AGORA_AUDIENCE_AUTH_ENABLED: "true" });
  const enabled = loadConfig({ AGORA_AUDIENCE_AUTH_ENABLED: "1" });
  assert.equal(disabled.agoraAudienceAuthEnabled, false);
  assert.equal(enabled.agoraAudienceAuthEnabled, true);
});
