import "reflect-metadata";
import { NestFactory } from "@nestjs/core";
import { AppModule, configureApp } from "./app.module.ts";
import { loadConfig } from "./config.ts";

const config = loadConfig();
const app = await NestFactory.create(AppModule.register(config));
configureApp(app);
app.enableShutdownHooks();
await app.listen(config.port);
console.log(`API Arène sur le port ${config.port}${config.regieToken ? "" : " (REGIE_TOKEN vide : régie fermée)"}`);
