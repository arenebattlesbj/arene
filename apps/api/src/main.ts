import "reflect-metadata";
import { mkdir, writeFile } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { NestFactory } from "@nestjs/core";
import { AppModule, configureApp, createOpenApiDocument } from "./app.module.ts";
import { loadConfig } from "./config.ts";

const config = loadConfig();
// rawBody: FedaPay notifications are verified on the exact bytes received.
const app = await NestFactory.create(AppModule.register(config), { rawBody: true });
// Log refused requests (method, path, status only: no body, no token) so test
// sessions show why an action fails on a phone.
app.use((request: { method: string; originalUrl: string }, response: { statusCode: number; on: (event: string, listener: () => void) => void }, next: () => void) => {
  response.on("finish", () => {
    if (response.statusCode >= 400) {
      console.warn(`Requête refusée : ${request.method} ${request.originalUrl.split("?")[0]} → ${response.statusCode}`);
    }
  });
  next();
});
configureApp(app);
const openApiOutputPath = process.env.OPENAPI_OUTPUT_PATH;
if (openApiOutputPath) {
  const outputPath = resolve(openApiOutputPath);
  await mkdir(dirname(outputPath), { recursive: true });
  await writeFile(outputPath, `${JSON.stringify(createOpenApiDocument(app), null, 2)}\n`);
  await app.close();
} else {
  app.enableShutdownHooks();
  await app.listen(config.port);
  console.log(`API Arène sur le port ${config.port}${config.regieToken ? "" : " (REGIE_TOKEN vide : régie fermée)"}`);
}
