import type { Env, LanguageCode } from '../types.ts';
import { handleDiscuss } from './discuss.ts';

function jsonResponse(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json; charset=utf-8' },
  });
}

export async function handleApiRequest(request: Request, env: Env): Promise<Response> {
  const url = new URL(request.url);
  const path = url.pathname;

  if (path === '/api/health') {
    return jsonResponse({ ok: true, service: 'shortlist-worker' });
  }

  if (path === '/api/verify-invite' && request.method === 'POST') {
    const body = (await request.json().catch(() => ({}))) as { code?: string };
    const code = (body.code ?? '').trim().toUpperCase();
    if (!code) return jsonResponse({ valid: false, error: 'Invite code required' }, 400);

    const row = await env.DB.prepare(
      'SELECT code, max_uses, used_count, active FROM invite_codes WHERE code = ?',
    )
      .bind(code)
      .first<{ code: string; max_uses: number; used_count: number; active: number }>();

    if (!row || !row.active || row.used_count >= row.max_uses) {
      return jsonResponse({ valid: false, error: 'Invalid or expired invite code' }, 403);
    }

    await env.DB.prepare(
      'UPDATE invite_codes SET used_count = used_count + 1 WHERE code = ?',
    )
      .bind(code)
      .run();

    return jsonResponse({ valid: true, code: row.code });
  }

  if (path === '/api/feed' && request.method === 'GET') {
    const lang = (url.searchParams.get('lang') ?? 'en') as LanguageCode;
    const validLang: LanguageCode = ['en', 'hi', 'mr'].includes(lang) ? lang : 'en';
    const state = url.searchParams.get('state') ?? 'Maharashtra';

    const orderBy =
      state === 'Maharashtra'
        ? 'maharashtra_flag DESC, published_at DESC'
        : 'published_at DESC';

    const rows = await env.DB.prepare(
      `SELECT id, source_id, source_url, published_at, exam, subject, paper,
              question_type, maharashtra_flag, priority, content_json,
              image_url, image_credit, is_correction, correction_note
       FROM news_items
       WHERE status = 'approved' AND priority != 'skip'
       ORDER BY ${orderBy}
       LIMIT 40`,
    ).all<Record<string, any>>();

    const items = rows.results.map((r) => {
      const content = r.content_json ? JSON.parse(r.content_json) : {};
      const localized = content[validLang] ?? content.en ?? {};
      return {
        id: r.id,
        source_id: r.source_id,
        source_url: r.source_url,
        published_at: r.published_at,
        exam: r.exam,
        subject: r.subject,
        paper: r.paper,
        question_type: r.question_type,
        maharashtra_flag: Boolean(r.maharashtra_flag),
        priority: r.priority,
        image_url: r.image_url || null,
        image_credit: r.image_credit || null,
        is_correction: Boolean(r.is_correction),
        correction_note: r.correction_note || null,
        ...localized,
      };
    });

    return jsonResponse({ items, lang: validLang });
  }

  if (path === '/api/report' && request.method === 'POST') {
    const body = (await request.json().catch(() => ({}))) as {
      news_id?: string;
      device_id?: string;
      reason?: string;
    };
    if (!body.news_id || !body.reason) {
      return jsonResponse({ error: 'news_id and reason required' }, 400);
    }
    await env.DB.prepare(
      'INSERT INTO reports (id, news_id, device_id, reason) VALUES (?, ?, ?, ?)',
    )
      .bind(
        crypto.randomUUID(),
        body.news_id,
        body.device_id ?? '',
        body.reason.slice(0, 500),
      )
      .run();
    return jsonResponse({ ok: true });
  }

  if (path === '/api/discuss' && request.method === 'POST') {
    return handleDiscuss(request, env);
  }

  return jsonResponse({ error: 'Not found' }, 404);
}
