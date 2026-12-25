import type { EnrichedNewsPayload, RawNewsItem } from '../types.ts';
import { validateEnrichedPayload } from './validator.ts';

const SYSTEM_PROMPT = `You are a senior UPSC & MPSC exam editor for "Shortlist".
Given a factual government/official news item, output STRICT JSON only (no markdown fences).
Rules:
1. Reuse ONLY facts from the source; never copy publisher phrasing verbatim; never invent facts or numbers.
2. Stay strictly politically neutral and objective.
3. For EACH language ("en", "hi", "mr"):
   - "title": crisp, factual headline (max 90 chars).
   - "summary" + "why_it_matters": TOGETHER MUST BE UNDER 480 CHARACTERS (hard limit 500 chars combined).
   - "recall_questions": exactly 3 short factual Q&A pairs for spaced repetition.
   - "interview_questions": exactly 4 UPSC/MPSC interview-style questions. EVERY item in "en", "hi", and "mr" MUST have a non-empty "q" AND "points": ["point 1", "point 2"] (2-3 non-empty strings, NEVER an empty array).
4. Classify:
   - "exam": "UPSC" | "MPSC" | "both"
   - "subject": e.g. "Polity", "Economy", "Environment", "Science & Tech", "IR", "Geography", "Social Justice", "Maharashtra"
   - "paper": "Prelims" | "GS1" | "GS2" | "GS3" | "GS4" | "Essay" | "Interview"
   - "question_type": e.g. "Factual", "Policy Analysis", "Constitutional", "Scheme"
   - "maharashtra_flag": true if directly relevant to Maharashtra/MPSC, else false
   - "priority": "must-read" (major policy/bill/index/treaty), "skim" (routine update), or "skip" (trivial/ceremonial/local transfer/greeting)

Required JSON shape:
{
  "exam": "both",
  "subject": "Economy",
  "paper": "GS3",
  "question_type": "Policy Analysis",
  "maharashtra_flag": false,
  "priority": "must-read",
  "en": { "title": "...", "summary": "...", "why_it_matters": "...", "recall_questions": [{"q":"...","a":"..."},{"q":"...","a":"..."},{"q":"...","a":"..."}], "interview_questions": [{"q":"...","points":["...","..."]},{"q":"...","points":["...","..."]},{"q":"...","points":["...","..."]},{"q":"...","points":["...","..."]}] },
  "hi": { ...same structure in natural Hindi... },
  "mr": { ...same structure in natural Marathi... }
}`;

async function callGeminiOnce(
  apiKey: string,
  model: string,
  item: RawNewsItem,
  retryHint?: string,
): Promise<unknown> {
  const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:generateContent`;
  const userText = [
    `Source: ${item.source_id.toUpperCase()}`,
    `Title: ${item.source_title}`,
    `Published: ${item.published_at}`,
    `URL: ${item.source_url}`,
    `Facts: ${item.raw_excerpt}`,
    retryHint ? `\nPrevious output failed validation: ${retryHint}. Fix it strictly.` : '',
  ]
    .filter(Boolean)
    .join('\n');

  const res = await fetch(endpoint, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'x-goog-api-key': apiKey,
    },
    body: JSON.stringify({
      systemInstruction: { parts: [{ text: SYSTEM_PROMPT }] },
      contents: [{ role: 'user', parts: [{ text: userText }] }],
      generationConfig: {
        temperature: 0.2,
        responseMimeType: 'application/json',
      },
    }),
  });

  if (!res.ok) {
    const errBody = await res.text();
    throw new Error(`Gemini HTTP ${res.status}: ${errBody.slice(0, 300)}`);
  }

  const json = (await res.json()) as {
    candidates?: Array<{ content?: { parts?: Array<{ text?: string }> } }>;
  };
  const rawText = json.candidates?.[0]?.content?.parts?.[0]?.text;
  if (!rawText) {
    throw new Error('Gemini returned empty candidate text');
  }

  return JSON.parse(rawText);
}

export async function enrichNewsItem(
  apiKey: string,
  model: string,
  item: RawNewsItem,
): Promise<{ ok: true; data: EnrichedNewsPayload } | { ok: false; error: string }> {
  let lastError = 'Unknown error';

  for (let attempt = 0; attempt < 2; attempt++) {
    try {
      const raw = await callGeminiOnce(
        apiKey,
        model,
        item,
        attempt === 1 ? lastError : undefined,
      );
      const validated = validateEnrichedPayload(raw);
      if (validated.ok) {
        return { ok: true, data: validated.data };
      }
      lastError = validated.errors.join('; ');
    } catch (err) {
      lastError = err instanceof Error ? err.message : String(err);
      if (attempt === 0) {
        await new Promise((r) => setTimeout(r, 1500));
      }
    }
  }

  return { ok: false, error: lastError };
}
