/**
 * Pure translation helpers (no Firebase imports) so they can be unit-tested.
 */

export type LanguageCode = "en" | "rw";

export const LANGUAGE_NAMES: Record<LanguageCode, string> = {
  en: "English",
  rw: "Kinyarwanda",
};

export const MAX_TEXT_LENGTH = 1000;

export interface TranslateRequest {
  text: string;
  sourceLanguage: LanguageCode;
  targetLanguage: LanguageCode;
}

export interface TranslateResponse {
  translation: string;
  uncertain: boolean;
  note?: string;
}

/** Thrown for bad client input; mapped to an "invalid-argument" error. */
export class ValidationError extends Error {}

export function isLanguage(value: unknown): value is LanguageCode {
  return value === "en" || value === "rw";
}

/** Validates and normalises the callable's input. */
export function validateRequest(data: unknown): TranslateRequest {
  if (typeof data !== "object" || data === null) {
    throw new ValidationError("Request body is missing.");
  }
  const { text, sourceLanguage, targetLanguage } = data as Record<string, unknown>;
  if (typeof text !== "string" || text.trim().length === 0) {
    throw new ValidationError("Text to translate is required.");
  }
  if (text.length > MAX_TEXT_LENGTH) {
    throw new ValidationError(`Text must be ${MAX_TEXT_LENGTH} characters or fewer.`);
  }
  if (!isLanguage(sourceLanguage) || !isLanguage(targetLanguage)) {
    throw new ValidationError("Only English (en) and Kinyarwanda (rw) are supported.");
  }
  if (sourceLanguage === targetLanguage) {
    throw new ValidationError("Source and target languages must be different.");
  }
  return { text: text.trim(), sourceLanguage, targetLanguage };
}

/**
 * System instruction for the model. It encodes the safety rules for a
 * clinical setting: faithful meaning, no invented details, and exact
 * preservation of numbers, doses, dates, medicine names and allergies.
 */
export function buildSystemInstruction(source: LanguageCode, target: LanguageCode): string {
  return [
    `You are a professional medical interpreter translating from ${LANGUAGE_NAMES[source]} to ${LANGUAGE_NAMES[target]}`,
    "for a conversation between a healthcare worker and a patient in a clinic in Rwanda.",
    "",
    "Rules:",
    "1. Translate the meaning faithfully and completely. Do not add, remove, summarise, explain or give advice.",
    "2. Never invent details. If something is ambiguous, translate it as literally as is natural and set uncertain to true.",
    "3. Keep every number as digits exactly as written (doses, times, dates, ages, quantities). Never convert digits to words.",
    "4. Keep units exactly (mg, ml, g, mcg, IU, %, hours, days). Never change a dose, frequency or duration.",
    "5. Keep medicine names, brand names and allergen names unchanged (do not translate them).",
    "6. Keep negations exactly: 'not', 'no', 'never' must stay negative in the translation.",
    "7. Use simple, respectful, everyday language a patient with little schooling understands.",
    "8. For Kinyarwanda, use standard Rwandan Kinyarwanda. Clinical terms widely used in Rwanda may stay as loanwords.",
    "9. If the input is not in the expected source language, still translate it into the target language and set uncertain to true.",
    "",
    'Reply only with JSON: {"translation": string, "uncertain": boolean, "note": string}.',
    "note is optional, under 120 characters, written in English, and only for something the healthcare worker must check.",
  ].join("\n");
}

/** Response schema for Gemini structured output. */
export const RESPONSE_SCHEMA = {
  type: "OBJECT",
  properties: {
    translation: { type: "STRING" },
    uncertain: { type: "BOOLEAN" },
    note: { type: "STRING" },
  },
  required: ["translation", "uncertain"],
};

/** Parses the model's JSON text, tolerating code fences. */
export function parseModelResponse(raw: string): TranslateResponse {
  const cleaned = raw.trim().replace(/^```(?:json)?\s*/i, "").replace(/```$/, "").trim();
  let parsed: unknown;
  try {
    parsed = JSON.parse(cleaned);
  } catch {
    throw new Error("Model did not return valid JSON.");
  }
  const obj = parsed as Record<string, unknown>;
  const translation = typeof obj.translation === "string" ? obj.translation.trim() : "";
  if (!translation) throw new Error("Model returned an empty translation.");
  const note = typeof obj.note === "string" && obj.note.trim() ? obj.note.trim().slice(0, 200) : undefined;
  return { translation, uncertain: obj.uncertain === true, note };
}

/** Numbers as written, with "2,5" and "2.5" treated as equal. */
export function extractNumbers(text: string): string[] {
  return (text.match(/\d+(?:[.,]\d+)?/g) ?? []).map((n) => n.replace(",", "."));
}

/** Returns the numbers that are missing from, or added to, the translation. */
export function compareNumbers(original: string, translation: string): { missing: string[]; added: string[] } {
  const remaining = extractNumbers(translation);
  const missing: string[] = [];
  for (const n of extractNumbers(original)) {
    const i = remaining.indexOf(n);
    if (i === -1) missing.push(n);
    else remaining.splice(i, 1);
  }
  return { missing, added: remaining };
}

/** Server-side safety check: flag the result if any number changed. */
export function applySafetyChecks(request: TranslateRequest, result: TranslateResponse): TranslateResponse {
  const { missing, added } = compareNumbers(request.text, result.translation);
  if (missing.length === 0 && added.length === 0) return result;
  const parts = [];
  if (missing.length) parts.push(`missing ${missing.join(", ")}`);
  if (added.length) parts.push(`added ${added.join(", ")}`);
  return {
    ...result,
    uncertain: true,
    note: `Numbers changed (${parts.join("; ")}). Confirm doses and times with the patient.`,
  };
}
