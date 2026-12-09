/**
 * Clinic Translator — Cloud Functions
 *
 * translateText: a callable function that translates between English and
 * Kinyarwanda with Google Gemini. The Gemini API key is stored in Cloud
 * Secret Manager (never in the app) and the function only serves
 * signed-in users, with a simple per-user rate limit.
 */
import { initializeApp } from "firebase-admin/app";
import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { setGlobalOptions } from "firebase-functions/v2";
import { defineSecret, defineString } from "firebase-functions/params";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";

import { GeminiError, translateWithGemini } from "./gemini";
import { ValidationError, applySafetyChecks, validateRequest } from "./translate";

initializeApp();
setGlobalOptions({ region: "us-central1", maxInstances: 5 });

// Set with: firebase functions:secrets:set GEMINI_API_KEY
const geminiApiKey = defineSecret("GEMINI_API_KEY");
// Optional override in functions/.env:  GEMINI_MODEL=gemini-3.8-flash
const geminiModel = defineString("GEMINI_MODEL", { default: "gemini-3.8-flash" });

const RATE_LIMIT = 60; // requests
const RATE_WINDOW_MS = 10 * 60 * 1000; // per 10 minutes

/** Fixed-window rate limit stored in rateLimits/{uid} (not readable by clients). */
async function checkRateLimit(uid: string): Promise<void> {
  const ref = getFirestore().collection("rateLimits").doc(uid);
  const allowed = await getFirestore().runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const now = Date.now();
    const windowStart = snap.exists ? (snap.get("windowStart") as number) : 0;
    const count = snap.exists ? (snap.get("count") as number) : 0;
    if (now - windowStart > RATE_WINDOW_MS) {
      tx.set(ref, { windowStart: now, count: 1, updatedAt: FieldValue.serverTimestamp() });
      return true;
    }
    if (count >= RATE_LIMIT) return false;
    tx.update(ref, { count: count + 1, updatedAt: FieldValue.serverTimestamp() });
    return true;
  });
  if (!allowed) {
    throw new HttpsError("resource-exhausted", "Too many translations. Please wait a few minutes.");
  }
}

export const translateText = onCall(
  { secrets: [geminiApiKey], timeoutSeconds: 30, memory: "256MiB" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Please log in to use translation.");
    }

    let input;
    try {
      input = validateRequest(request.data);
    } catch (e) {
      if (e instanceof ValidationError) throw new HttpsError("invalid-argument", e.message);
      throw e;
    }

    const apiKey = geminiApiKey.value();
    if (!apiKey) {
      throw new HttpsError("failed-precondition", "The translation service has no API key configured.");
    }

    await checkRateLimit(request.auth.uid);

    try {
      const result = await translateWithGemini(input, { apiKey, model: geminiModel.value() });
      const checked = applySafetyChecks(input, result);
      // Log metadata only: never the medical content of the conversation.
      logger.info("translated", {
        uid: request.auth.uid,
        pair: `${input.sourceLanguage}->${input.targetLanguage}`,
        chars: input.text.length,
        uncertain: checked.uncertain,
      });
      return checked;
    } catch (e) {
      if (e instanceof GeminiError) {
        logger.error("Gemini error", { status: e.status, body: e.body });
        if (e.status === 429) throw new HttpsError("resource-exhausted", "The AI service is busy. Please retry.");
        if (e.status === 400 || e.status === 403 || e.status === 404) {
          throw new HttpsError("failed-precondition", "The AI service is not configured correctly (check the API key and model).");
        }
        throw new HttpsError("unavailable", "The AI service is temporarily unavailable. Please retry.");
      }
      if (e instanceof Error && e.name === "AbortError") {
        throw new HttpsError("deadline-exceeded", "The translation took too long. Please retry.");
      }
      logger.error("Translation failed", { message: e instanceof Error ? e.message : String(e) });
      throw new HttpsError("internal", "Translation failed. Please retry.");
    }
  },
);
