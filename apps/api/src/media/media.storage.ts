import {
  DeleteObjectCommand,
  GetObjectCommand,
  HeadObjectCommand,
  PutObjectCommand,
  S3Client,
} from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";
import { Inject, Injectable, ServiceUnavailableException, type OnApplicationShutdown } from "@nestjs/common";
import { createReadStream, createWriteStream } from "node:fs";
import { stat } from "node:fs/promises";
import { Readable } from "node:stream";
import { pipeline } from "node:stream/promises";
import { CONFIG, type AppConfig } from "../config.ts";

export const MEDIA_STORAGE = Symbol("MEDIA_STORAGE");

export interface StoredObjectMetadata {
  sizeBytes: number;
  contentType: string | null;
}

export interface MediaStorage {
  createUploadUrl(key: string, contentType: string, sizeBytes: number, expiresSeconds: number): Promise<string>;
  head(key: string): Promise<StoredObjectMetadata | null>;
  download(key: string, destination: string): Promise<void>;
  upload(key: string, source: string, contentType: string): Promise<void>;
  createReadUrl(key: string, expiresSeconds: number): Promise<string>;
  delete(key: string): Promise<void>;
}

@Injectable()
export class S3MediaStorage implements MediaStorage, OnApplicationShutdown {
  private readonly client: S3Client;
  private readonly bucket: string;
  private readonly configured: boolean;

  constructor(@Inject(CONFIG) config: AppConfig) {
    this.bucket = config.mediaStorageBucket ?? "";
    this.configured = Boolean(
      config.mediaStorageEndpoint &&
      config.mediaStorageAccessKeyId &&
      config.mediaStorageSecretAccessKey &&
      config.mediaStorageBucket,
    );
    this.client = new S3Client({
      endpoint: config.mediaStorageEndpoint,
      region: config.mediaStorageRegion ?? "auto",
      forcePathStyle: true,
      // Sinon le SDK signe dans les liens d'envoi l'empreinte CRC32 d'un corps vide :
      // le stockage refuse alors chaque fichier réel (BadDigest).
      requestChecksumCalculation: "WHEN_REQUIRED",
      responseChecksumValidation: "WHEN_REQUIRED",
      credentials:
        config.mediaStorageAccessKeyId && config.mediaStorageSecretAccessKey
          ? {
              accessKeyId: config.mediaStorageAccessKeyId,
              secretAccessKey: config.mediaStorageSecretAccessKey,
            }
          : undefined,
    });
  }

  async createUploadUrl(key: string, contentType: string, sizeBytes: number, expiresSeconds: number): Promise<string> {
    this.ensureConfigured();
    return getSignedUrl(
      this.client,
      new PutObjectCommand({
        Bucket: this.bucket,
        Key: key,
        ContentType: contentType,
        ContentLength: sizeBytes,
      }),
      { expiresIn: expiresSeconds },
    );
  }

  async head(key: string): Promise<StoredObjectMetadata | null> {
    this.ensureConfigured();
    try {
      const result = await this.client.send(new HeadObjectCommand({ Bucket: this.bucket, Key: key }));
      if (result.ContentLength === undefined) return null;
      return { sizeBytes: result.ContentLength, contentType: result.ContentType ?? null };
    } catch (error) {
      if (isMissingObject(error)) return null;
      throw new ServiceUnavailableException("Le stockage des médias est indisponible.", { cause: error });
    }
  }

  async download(key: string, destination: string): Promise<void> {
    this.ensureConfigured();
    try {
      const result = await this.client.send(new GetObjectCommand({ Bucket: this.bucket, Key: key }));
      if (!result.Body) throw new Error("Le stockage a retourné un objet vide.");
      await pipeline(result.Body as Readable, createWriteStream(destination, { flags: "wx" }));
    } catch (error) {
      throw new ServiceUnavailableException("Le média source ne peut pas être téléchargé.", { cause: error });
    }
  }

  async upload(key: string, source: string, contentType: string): Promise<void> {
    this.ensureConfigured();
    try {
      const file = await stat(source);
      await this.client.send(
        new PutObjectCommand({
          Bucket: this.bucket,
          Key: key,
          Body: createReadStream(source),
          ContentLength: file.size,
          ContentType: contentType,
        }),
      );
    } catch (error) {
      throw new ServiceUnavailableException("Le média traité ne peut pas être enregistré.", { cause: error });
    }
  }

  async createReadUrl(key: string, expiresSeconds: number): Promise<string> {
    this.ensureConfigured();
    try {
      return await getSignedUrl(
        this.client,
        new GetObjectCommand({ Bucket: this.bucket, Key: key }),
        { expiresIn: expiresSeconds },
      );
    } catch (error) {
      throw new ServiceUnavailableException("Le lien privé du média ne peut pas être créé.", { cause: error });
    }
  }

  async delete(key: string): Promise<void> {
    this.ensureConfigured();
    try {
      await this.client.send(new DeleteObjectCommand({ Bucket: this.bucket, Key: key }));
    } catch (error) {
      throw new ServiceUnavailableException("Un média expiré ne peut pas être supprimé du stockage.", { cause: error });
    }
  }

  onApplicationShutdown(): void {
    this.client.destroy();
  }

  private ensureConfigured(): void {
    if (!this.configured) {
      throw new ServiceUnavailableException("Le stockage média n’est pas configuré.");
    }
  }
}

@Injectable()
export class InMemoryMediaStorage implements MediaStorage {
  private readonly objects = new Map<string, StoredObjectMetadata>();
  readonly readUrlRequests: Array<{ key: string; expiresSeconds: number }> = [];

  async createUploadUrl(key: string, contentType: string, sizeBytes: number): Promise<string> {
    return `https://storage.test/upload/${encodeURIComponent(key)}?type=${encodeURIComponent(contentType)}&size=${sizeBytes}`;
  }

  async head(key: string): Promise<StoredObjectMetadata | null> {
    return this.objects.get(key) ?? null;
  }

  async download(): Promise<void> {
    throw new Error("Le stockage mémoire ne contient pas de fichier de test.");
  }

  async upload(key: string, source: string, contentType: string): Promise<void> {
    const file = await stat(source);
    this.objects.set(key, { sizeBytes: file.size, contentType });
  }

  async createReadUrl(key: string, expiresSeconds: number): Promise<string> {
    if (!this.objects.has(key)) throw new Error("Objet de test introuvable.");
    this.readUrlRequests.push({ key, expiresSeconds });
    return `https://storage.test/read/${encodeURIComponent(key)}`;
  }

  async delete(key: string): Promise<void> {
    this.objects.delete(key);
  }

  seed(key: string, metadata: StoredObjectMetadata): void {
    this.objects.set(key, metadata);
  }
}

function isMissingObject(error: unknown): boolean {
  return typeof error === "object" && error !== null && "$metadata" in error &&
    typeof error.$metadata === "object" && error.$metadata !== null && "httpStatusCode" in error.$metadata &&
    error.$metadata.httpStatusCode === 404;
}
