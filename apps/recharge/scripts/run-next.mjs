import { spawn } from "node:child_process";
import { existsSync } from "node:fs";
import path from "node:path";
import process from "node:process";
import { fileURLToPath } from "node:url";

const appRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const envFile = path.resolve(appRoot, "../../.env");

if (existsSync(envFile)) {
  process.loadEnvFile(envFile);
}

const nextCli = path.resolve(appRoot, "node_modules/next/dist/bin/next");
const command = process.argv[2];
const nextProcess = spawn(
  process.execPath,
  [nextCli, ...process.argv.slice(2)],
  {
    cwd: appRoot,
    stdio: "inherit",
    env: {
      ...process.env,
      NODE_ENV: command === "dev" ? "development" : "production",
    },
  },
);

nextProcess.on("error", (error) => {
  console.error(error);
  process.exitCode = 1;
});

nextProcess.on("exit", (code) => {
  process.exitCode = code ?? 1;
});
