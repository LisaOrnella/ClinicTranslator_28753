import { strict as assert } from "node:assert";
import { describe, it } from "node:test";

import {
  ValidationError,
  applySafetyChecks,
  buildSystemInstruction,
  compareNumbers,
  parseModelResponse,
  validateRequest,
} from "../src/translate";

describe("validateRequest", () => {
  it("accepts English to Kinyarwanda", () => {
    const r = validateRequest({ text: "  Where does it hurt? ", sourceLanguage: "en", targetLanguage: "rw" });
    assert.equal(r.text, "Where does it hurt?");
  });

  it("rejects French and other languages", () => {
    assert.throws(() => validateRequest({ text: "Bonjour", sourceLanguage: "fr", targetLanguage: "en" }), ValidationError);
  });

  it("rejects empty, too long and same-language requests", () => {
    assert.throws(() => validateRequest({ text: "  ", sourceLanguage: "en", targetLanguage: "rw" }), ValidationError);
    assert.throws(() => validateRequest({ text: "a".repeat(1001), sourceLanguage: "en", targetLanguage: "rw" }), ValidationError);
    assert.throws(() => validateRequest({ text: "Hi", sourceLanguage: "en", targetLanguage: "en" }), ValidationError);
    assert.throws(() => validateRequest(null), ValidationError);
  });
});

describe("parseModelResponse", () => {
  it("parses plain JSON", () => {
    const r = parseModelResponse('{"translation":"Muraho","uncertain":false}');
    assert.deepEqual(r, { translation: "Muraho", uncertain: false, note: undefined });
  });

  it("tolerates code fences", () => {
    const r = parseModelResponse('```json\n{"translation":"Yego","uncertain":true,"note":"short"}\n```');
    assert.equal(r.translation, "Yego");
    assert.equal(r.uncertain, true);
    assert.equal(r.note, "short");
  });

  it("rejects empty or invalid output", () => {
    assert.throws(() => parseModelResponse("not json"));
    assert.throws(() => parseModelResponse('{"translation":"","uncertain":false}'));
  });
});

describe("number safety", () => {
  it("passes when numbers are kept", () => {
    assert.deepEqual(compareNumbers("Take 2 tablets 3 times a day", "Fata ibinini 2 inshuro 3 ku munsi"), {
      missing: [],
      added: [],
    });
  });

  it("detects a changed dose", () => {
    const result = applySafetyChecks(
      { text: "Take 500 mg every 8 hours", sourceLanguage: "en", targetLanguage: "rw" },
      { translation: "Fata mg 50 buri masaha 8", uncertain: false },
    );
    assert.equal(result.uncertain, true);
    assert.match(result.note ?? "", /missing 500/);
    assert.match(result.note ?? "", /added 50/);
  });

  it("treats decimal comma and point as equal", () => {
    assert.deepEqual(compareNumbers("2,5 ml", "2.5 ml"), { missing: [], added: [] });
  });
});

describe("system instruction", () => {
  it("names both languages and the number rule", () => {
    const s = buildSystemInstruction("en", "rw");
    assert.match(s, /English to Kinyarwanda/);
    assert.match(s, /Keep every number as digits/);
    assert.doesNotMatch(s, /French/);
  });
});
