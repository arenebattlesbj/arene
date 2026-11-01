import assert from "node:assert/strict";
import { test } from "node:test";
import {
  MAX_IMAGE_BYTES,
  MAX_IMAGE_DIMENSION,
  MAX_VIDEO_BYTES,
  canTransitionMedia,
  validateMediaUpload,
  validateProbedMedia,
} from "./media.ts";

test("les limites d’envoi distinguent les images et les vidéos", () => {
  assert.equal(validateMediaUpload({ mediaType: "image", contentType: "image/jpeg", sizeBytes: MAX_IMAGE_BYTES }), true);
  assert.equal(validateMediaUpload({ mediaType: "image", contentType: "image/jpeg", sizeBytes: MAX_IMAGE_BYTES + 1 }), false);
  assert.equal(validateMediaUpload({ mediaType: "video", contentType: "video/mp4", sizeBytes: MAX_VIDEO_BYTES }), true);
  assert.equal(validateMediaUpload({ mediaType: "video", contentType: "video/avi", sizeBytes: 100 }), false);
  assert.equal(validateMediaUpload({ mediaType: "video", contentType: "video/mp4", sizeBytes: 0 }), false);
});

test("la vérification réelle exige une correspondance exacte du type déclaré", () => {
  const image = {
    mediaType: "image" as const,
    contentType: "image/png",
    width: 640,
    height: 480,
    durationSeconds: null,
  };
  assert.equal(validateProbedMedia("image", "image/png", image), true);
  assert.equal(validateProbedMedia("image", "image/jpeg", image), false);
  assert.equal(validateProbedMedia("image", "image/png", { ...image, width: MAX_IMAGE_DIMENSION + 1 }), false);
  assert.equal(validateProbedMedia("image", "image/png", { ...image, height: MAX_IMAGE_DIMENSION }), true);
  const video = {
    mediaType: "video" as const,
    contentType: "video/mp4",
    width: 640,
    height: 480,
    durationSeconds: 30,
  };
  assert.equal(validateProbedMedia("video", "video/mp4", video), true);
  assert.equal(validateProbedMedia("video", "video/quicktime", video), false);
});

test("les transitions ne publient qu’après traitement et modération", () => {
  assert.equal(canTransitionMedia("uploading", "queued"), true);
  assert.equal(canTransitionMedia("queued", "pending_moderation"), false);
  assert.equal(canTransitionMedia("processing", "pending_moderation"), true);
  assert.equal(canTransitionMedia("pending_moderation", "ready"), true);
  assert.equal(canTransitionMedia("failed", "ready"), false);
  assert.equal(canTransitionMedia("rejected", "ready"), false);
});
