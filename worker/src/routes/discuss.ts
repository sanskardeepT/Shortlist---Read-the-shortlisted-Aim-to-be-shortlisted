import type { Env, LanguageCode } from '../types.ts';

interface ChatTurn {
  role: 'user' | 'model';
  text: string;
}

interface DiscussBody {
  invite_code?: string;
  device_id?: string;
  news_id?: string;
  lang?: string;
  profile?: {
    exam?: string;
    home_district?: string;
    degree?: string;
    hobby?: string;
  };
  history?: ChatTurn[];
  message?: string;
}

function getIstDate(): string {
  return new Date(Date.now() + 5.5 * 60 * 60 * 1000).toISOString().slice(0, 10);
}

function jsonRes(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json; charset=utf-8' },
  });
}

export async function handleDiscuss(request: Request, env: Env): Promise<Response> {
  const body = (await request.json().catch(() => ({}))) as DiscussBody;
  const inviteCode = (body.invite_code ?? '').trim().toUpperCase();
  const deviceId = (body.device_id ?? '').trim();
  const newsId = (body.news_id ?? '').trim();
  const message = (body.message ?? '').trim();
  const lang: LanguageCode = ['en', 'hi', 'mr'].includes(body.lang ?? '')
    ? (body.lang as LanguageCode)
    : 'en';

  if (!inviteCode || !deviceId || !newsId || !message) {
    return jsonRes({ ok: false, error: 'Missing required fields' }, 400);
  }

  // 1. Verify invite code on every request
  const invite = await env.DB.prepare(
    'SELECT active FROM invite_codes WHERE code = ?',
  )
    .bind(inviteCode)
    .first<{ active: number }>();

  if (!invite || !invite.active) {
    return jsonRes({ ok: false, error: 'Invalid invite code' }, 403);
  }

  // 2. Check per-device and global daily caps
  const dateIst = getIstDate();
  const cfgRows = await env.DB.prepare(
    "SELECT key, value FROM config WHERE key IN ('gemini_model', 'daily_device_chat_cap', 'daily_global_chat_cap')",
  ).all<{ key: string; value: string }>();

  const cfg: Record<string, string> = {};
  for (const r of cfgRows.results) cfg[r.key] = r.value;

  const model = cfg.gemini_model || 'gemini-3.5-flash-lite';
  const deviceCap = Number(cfg.daily_device_chat_cap || '15');
  const globalCap = Number(cfg.daily_global_chat_cap || '500');

  const usageId = `${deviceId}:${dateIst}`;
  const deviceRow = await env.DB.prepare(
    'SELECT count FROM chat_usage WHERE id = ?',
  )
    .bind(usageId)
    .first<{ count: number }>();
  const deviceCount = deviceRow?.count ?? 0;

  if (deviceCount >= deviceCap) {
    return jsonRes(
      { ok: false, fallback: true, reason: 'Daily device chat limit reached' },
      429,
    );
  }

  const globalRow = await env.DB.prepare(
    'SELECT COALESCE(SUM(count), 0) AS total FROM chat_usage WHERE date_ist = ?',
  )
    .bind(dateIst)
    .first<{ total: number }>();
  if ((globalRow?.total ?? 0) >= globalCap) {
    return jsonRes(
      { ok: false, fallback: true, reason: 'Daily global chat limit reached' },
      429,
    );
  }

  // 3. Load approved news item
  const item = await env.DB.prepare(
    "SELECT exam, subject, paper, content_json FROM news_items WHERE id = ? AND status = 'approved'",
  )
    .bind(newsId)
    .first<{
      exam: string;
      subject: string;
      paper: string;
      content_json: string;
    }>();

  if (!item) {
    return jsonRes({ ok: false, error: 'News item not found' }, 404);
  }

  const content = JSON.parse(item.content_json) as Record<
    string,
    { title: string; summary: string; why_it_matters: string }
  >;
  const localized = content[lang] ?? content.en;
  const langName = lang === 'hi' ? 'Hindi' : lang === 'mr' ? 'Marathi' : 'English';

  const profile = body.profile ?? {};
  const systemPrompt = `You are a UPSC/MPSC interview board member on "Shortlist".
Respond ONLY in ${langName}.
STRICT RULES:
1. Discuss ONLY this news item:
   Title: ${localized.title}
   Summary: ${localized.summary}
   Why it matters: ${localized.why_it_matters}
   Subject/Paper: ${item.subject} (${item.paper})
2. Candidate profile (use only when relevant): Exam=${profile.exam ?? 'UPSC'}, District=${profile.home_district || 'N/A'}, Degree=${profile.degree || 'N/A'}, Hobby=${profile.hobby || 'N/A'}.
3. Evaluate the candidate's answer briefly, give sharp constructive feedback, and ask ONE focused follow-up question.
4. If you add extra context not in the item, prefix it with "Background, please verify:".
5. If asked about anything unrelated to this news item, politely refuse and steer back to this item.
6. If unsure of a fact, say "I don't know". Stay strictly politically neutral. Keep replies concise (under 140 words).`;

  // Last 6 turns only
  const recentTurns = (body.history ?? []).slice(-6).map((t) => ({
    role: t.role === 'model' ? 'model' : 'user',
    parts: [{ text: String(t.text ?? '').slice(0, 800) }],
  }));

  recentTurns.push({
    role: 'user',
    parts: [{ text: message.slice(0, 800) }],
  });

  try {
    const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:generateContent`;
    const res = await fetch(endpoint, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': env.GEMINI_API_KEY,
      },
      body: JSON.stringify({
        systemInstruction: { parts: [{ text: systemPrompt }] },
        contents: recentTurns,
        generationConfig: { temperature: 0.4, maxOutputTokens: 350 },
      }),
    });

    if (!res.ok) {
      return jsonRes(
        { ok: false, fallback: true, reason: `Gemini HTTP ${res.status}` },
        502,
      );
    }

    const data = (await res.json()) as {
      candidates?: Array<{ content?: { parts?: Array<{ text?: string }> } }>;
    };
    const reply = data.candidates?.[0]?.content?.parts?.[0]?.text?.trim();
    if (!reply) {
      return jsonRes(
        { ok: false, fallback: true, reason: 'Empty AI response' },
        502,
      );
    }

    // Increment usage only on successful reply
    await env.DB.prepare(
      `INSERT INTO chat_usage (id, device_id, date_ist, count) VALUES (?, ?, ?, 1)
       ON CONFLICT(id) DO UPDATE SET count = count + 1`,
    )
      .bind(usageId, deviceId, dateIst)
      .run();

    return jsonRes({
      ok: true,
      reply,
      remaining_device_quota: Math.max(0, deviceCap - (deviceCount + 1)),
    });
  } catch {
    return jsonRes(
      { ok: false, fallback: true, reason: 'AI service unreachable' },
      502,
    );
  }
}
