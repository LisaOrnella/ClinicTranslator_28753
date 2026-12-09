import {
  RESPONSE_SCHEMA,
  TranslateRequest,
  TranslateResponse,
  buildSystemInstruction,
  parseModelResponse,
} from "./translate";

const API_BASE = "https://generativelanguage.googleapis.com/v1beta/models";

/** Calls the Gemini API (Google AI Studio key) and returns a parsed translation. */
export async function translateWithGemini(
  request: TranslateRequest,
  options: { apiKey: string; model: string; timeoutMs?: number },
): Promise<TranslateResponse> {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), options.timeoutMs ?? 25_000);
  try {
    const response = await fetch(`${API_BASE}/${encodeURIComponent(options.model)}:generateContent`, {
      method: "POST",
      signal: controller.signal,
      headers: {
        "Content-Type": "application/json",
        "x-goog-api-key": options.apiKey,
      },
      body: JSON.stringify({
        systemInstruction: {
          parts: [{ text: buildSystemInstruction(request.sourceLanguage, request.targetLanguage) }],
        },
        contents: [{ role: "user", parts: [{ text: request.text }] }],
        generationConfig: {
          temperature: 0.1,
          responseMimeType: "application/json",
          responseSchema: RESPONSE_SCHEMA,
        },
      }),
    });

    if (!response.ok) {
      const body = await response.text();
      throw new GeminiError(response.status, body.slice(0, 500));
    }

    const json = (await response.json()) as {
      candidates?: { content?: { parts?: { text?: string }[] }; finishReason?: string }[];
      promptFeedback?: { blockReason?: string };
    };
    if (json.promptFeedback?.blockReason) {
      throw new GeminiError(400, `Blocked: ${json.promptFeedback.blockReason}`);
    }
    const text = json.candidates?.[0]?.content?.parts?.map((p) => p.text ?? "").join("") ?? "";
    return parseModelResponse(text);
  } finally {
    clearTimeout(timer);
  }
}

export class GeminiError extends Error {
  constructor(
    readonly status: number,
    readonly body: string,
  ) {
    super(`Gemini API error ${status}`);
  }
}
