import { enrichNewsItem } from '../ai/gemini.ts';
import { runPipeline } from '../cron/pipeline.ts';
import { sendMustReadPush } from '../fcm.ts';
import type { Env } from '../types.ts';
import {
  clearAdminCookie,
  createAdminCookie,
  isAdminAuthenticated,
} from './auth.ts';

function esc(str: unknown): string {
  return String(str ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function htmlResponse(
  body: string,
  status = 200,
  headers?: Record<string, string>,
): Response {
  return new Response(body, {
    status,
    headers: { 'Content-Type': 'text/html; charset=utf-8', ...headers },
  });
}

function renderLoginPage(error?: string): string {
  return `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Shortlist Admin — Sign In</title>
  <style>
    body { font-family: system-ui, -apple-system, sans-serif; background: #FAF8F5; color: #18181B; display: grid; place-items: center; min-height: 100vh; margin: 0; padding: 16px; }
    .card { background: #fff; border: 1px solid #E4E1DA; border-radius: 10px; padding: 28px; width: 100%; max-width: 340px; box-shadow: 0 2px 8px rgba(0,0,0,0.04); }
    h1 { font-size: 20px; margin: 0 0 6px; }
    p { font-size: 13px; color: #52525B; margin: 0 0 18px; }
    input, button { width: 100%; padding: 11px 12px; font-size: 15px; border-radius: 8px; box-sizing: border-box; }
    input { border: 1px solid #D4D4D8; margin-bottom: 12px; }
    button { background: #B83A24; color: #fff; border: none; cursor: pointer; font-weight: 600; }
    .err { color: #B83A24; font-size: 13px; margin-bottom: 10px; }
  </style>
</head>
<body>
  <form class="card" method="POST" action="/admin/login">
    <h1>Shortlist Admin</h1>
    <p>Editorial review & approval</p>
    ${error ? `<div class="err">${esc(error)}</div>` : ''}
    <input type="password" name="password" placeholder="Admin password" required autofocus>
    <button type="submit">Sign In</button>
  </form>
</body>
</html>`;
}

export async function handleAdminRequest(request: Request, env: Env): Promise<Response> {
  const url = new URL(request.url);
  const path = url.pathname;

  if (path === '/admin/login' && request.method === 'POST') {
    const form = await request.formData();
    const pwd = String(form.get('password') ?? '');
    if (pwd !== env.ADMIN_PASSWORD) {
      return htmlResponse(renderLoginPage('Invalid password'), 401);
    }
    const cookie = await createAdminCookie(env.ADMIN_PASSWORD);
    return new Response(null, {
      status: 303,
      headers: { Location: '/admin', 'Set-Cookie': cookie },
    });
  }

  if (path === '/admin/logout') {
    return new Response(null, {
      status: 303,
      headers: { Location: '/admin', 'Set-Cookie': clearAdminCookie() },
    });
  }

  const authed = await isAdminAuthenticated(request, env.ADMIN_PASSWORD);
  if (!authed) {
    return htmlResponse(renderLoginPage(), 200);
  }

  if (path === '/admin/run-pipeline' && request.method === 'POST') {
    const summary = await runPipeline(env);
    const errNote = summary.adapterErrors.length
      ? ` | Adapter errors: ${summary.adapterErrors.join('; ')}`
      : '';
    return new Response(null, {
      status: 303,
      headers: {
        Location: `/admin?msg=${encodeURIComponent(
          `Fetched ${summary.fetched}, added ${summary.inserted} drafts, ${summary.skippedDuplicates} duplicates, ${summary.aiFailures} AI errors${errNote}`,
        )}`,
      },
    });
  }

  const retryMatch = path.match(/^\/admin\/retry\/([^/]+)$/);
  if (retryMatch && request.method === 'POST') {
    const id = retryMatch[1];
    const row = await env.DB.prepare(
      'SELECT source_id, source_url, source_title, published_at, raw_excerpt FROM news_items WHERE id = ?',
    )
      .bind(id)
      .first<Record<string, any>>();
    if (!row) return new Response('Not found', { status: 404 });

    const modelRow = await env.DB.prepare("SELECT value FROM config WHERE key = 'gemini_model'")
      .first<{ value: string }>();
    const model = modelRow?.value ?? 'gemini-3.5-flash-lite';

    const enriched = await enrichNewsItem(env.GEMINI_API_KEY, model, {
      source_id: row.source_id,
      source_url: row.source_url,
      source_title: row.source_title,
      published_at: row.published_at,
      raw_excerpt: row.raw_excerpt || row.source_title,
    });

    if (enriched.ok) {
      const d = enriched.data;
      await env.DB.prepare(
        `UPDATE news_items SET
          exam = ?, subject = ?, paper = ?, question_type = ?,
          maharashtra_flag = ?, priority = ?,
          content_json = ?, ai_error = NULL
        WHERE id = ?`,
      )
        .bind(
          d.exam,
          d.subject,
          d.paper,
          d.question_type,
          d.maharashtra_flag ? 1 : 0,
          d.priority,
          JSON.stringify({ en: d.en, hi: d.hi, mr: d.mr }),
          id,
        )
        .run();
      return new Response(null, {
        status: 303,
        headers: { Location: '/admin?msg=AI+enrichment+succeeded' },
      });
    }

    await env.DB.prepare('UPDATE news_items SET ai_error = ? WHERE id = ?')
      .bind(enriched.error.slice(0, 500), id)
      .run();
    return new Response(null, {
      status: 303,
      headers: {
        Location: `/admin?msg=${encodeURIComponent(`Retry failed: ${enriched.error.slice(0, 120)}`)}`,
      },
    });
  }

  if (path === '/admin/config' && request.method === 'POST') {
    const form = await request.formData();
    const model = String(form.get('gemini_model') ?? 'gemini-3.5-flash-lite').trim();
    if (model) {
      await env.DB.prepare(
        "INSERT OR REPLACE INTO config (key, value, updated_at) VALUES ('gemini_model', ?, datetime('now'))",
      )
        .bind(model)
        .run();
    }
    return new Response(null, {
      status: 303,
      headers: { Location: '/admin?msg=Config+saved' },
    });
  }

  const itemMatch = path.match(/^\/admin\/item\/([^/]+)$/);
  if (itemMatch && request.method === 'POST') {
    const id = itemMatch[1];
    const form = await request.formData();
    const action = String(form.get('action') ?? 'save');

    const row = await env.DB.prepare('SELECT content_json FROM news_items WHERE id = ?')
      .bind(id)
      .first<{ content_json: string | null }>();

    if (!row) return new Response('Not found', { status: 404 });

    let content: Record<string, any> = {};
    try {
      content = row.content_json ? JSON.parse(row.content_json) : {};
    } catch {
      content = {};
    }

    for (const lang of ['en', 'hi', 'mr']) {
      const summary = String(form.get(`${lang}_summary`) ?? '').trim();
      const why = String(form.get(`${lang}_why`) ?? '').trim();
      if (summary.length + why.length > 500) {
        return new Response(
          `Error: ${lang} summary + why_it_matters exceeds 500 characters (${summary.length + why.length})`,
          { status: 400 },
        );
      }
      content[lang] = {
        ...(content[lang] ?? { recall_questions: [], interview_questions: [] }),
        title: String(form.get(`${lang}_title`) ?? '').trim(),
        summary,
        why_it_matters: why,
      };
    }

    const status =
      action === 'approve' ? 'approved' : action === 'reject' ? 'rejected' : 'draft';
    const approvedAt = status === 'approved' ? new Date().toISOString() : null;

    await env.DB.prepare(
      `UPDATE news_items SET
        status = ?,
        exam = ?,
        subject = ?,
        paper = ?,
        priority = ?,
        maharashtra_flag = ?,
        image_url = ?,
        image_credit = ?,
        is_correction = ?,
        correction_note = ?,
        content_json = ?,
        approved_at = COALESCE(?, approved_at)
      WHERE id = ?`,
    )
      .bind(
        status,
        String(form.get('exam') ?? 'both'),
        String(form.get('subject') ?? ''),
        String(form.get('paper') ?? 'Prelims'),
        String(form.get('priority') ?? 'skim'),
        form.get('maharashtra_flag') === 'on' ? 1 : 0,
        String(form.get('image_url') ?? '').trim(),
        String(form.get('image_credit') ?? '').trim(),
        form.get('is_correction') === 'on' ? 1 : 0,
        String(form.get('correction_note') ?? '').trim(),
        JSON.stringify(content),
        approvedAt,
        id,
      )
      .run();

    let pushNote = '';
    if (status === 'approved' && String(form.get('priority') ?? '') === 'must-read') {
      const exam = String(form.get('exam') ?? 'both');
      for (const lang of ['en', 'hi', 'mr'] as const) {
        const title = String(content[lang]?.title ?? '').trim();
        if (title) {
          const res = await sendMustReadPush(env, { newsId: id, exam, title, lang });
          pushNote = res.sent ? ' (Push sent)' : ` (Push skipped: ${res.reason})`;
          break;
        }
      }
    }

    return new Response(null, {
      status: 303,
      headers: { Location: `/admin?msg=${encodeURIComponent(`Item ${status}${pushNote}`)}` },
    });
  }

  const tab = url.searchParams.get('tab') || 'draft';
  const msg = url.searchParams.get('msg') || '';
  const modelRow = await env.DB.prepare("SELECT value FROM config WHERE key = 'gemini_model'")
    .first<{ value: string }>();
  const currentModel = modelRow?.value ?? 'gemini-3.5-flash-lite';

  const countsRes = await env.DB.prepare(
    'SELECT status, COUNT(*) as cnt FROM news_items GROUP BY status',
  ).all<{ status: string; cnt: number }>();
  const counts: Record<string, number> = { draft: 0, approved: 0, rejected: 0 };
  for (const r of countsRes.results) counts[r.status] = r.cnt;

  const itemsRes = await env.DB.prepare(
    'SELECT * FROM news_items WHERE status = ? ORDER BY published_at DESC LIMIT 30',
  )
    .bind(tab)
    .all<Record<string, any>>();

  const itemsHtml = itemsRes.results
    .map((item) => {
      let c: Record<string, any> = {};
      try {
        c = item.content_json ? JSON.parse(item.content_json) : {};
      } catch {
        c = {};
      }
      const priorityClass =
        item.priority === 'must-read'
          ? 'pill-must'
          : item.priority === 'skip'
            ? 'pill-skip'
            : 'pill-skim';

      return `<article class="card">
        <div class="card-head">
          <div class="badges">
            <span class="pill">${esc(item.source_id.toUpperCase())}</span>
            <span class="pill ${priorityClass}">${esc(item.priority || 'unclassified')}</span>
            ${item.subject ? `<span class="pill">${esc(item.subject)}</span>` : ''}
          </div>
          <a class="src-link" href="${esc(item.source_url)}" target="_blank" rel="noreferrer">${esc(item.source_title)} ↗</a>
        </div>
        ${
          item.ai_error
            ? `<div class="err-box">
                <span><strong>AI Error:</strong> ${esc(item.ai_error)}</span>
                <form method="POST" action="/admin/retry/${esc(item.id)}" style="margin:0">
                  <button type="submit" class="btn-retry">Retry AI</button>
                </form>
              </div>`
            : ''
        }
        <form method="POST" action="/admin/item/${esc(item.id)}">
          <div class="grid-meta">
            <label>Exam <select name="exam">
              ${['UPSC', 'MPSC', 'both'].map((v) => `<option value="${v}" ${item.exam === v ? 'selected' : ''}>${v}</option>`).join('')}
            </select></label>
            <label>Paper <select name="paper">
              ${['Prelims', 'GS1', 'GS2', 'GS3', 'GS4', 'Essay', 'Interview'].map((v) => `<option value="${v}" ${item.paper === v ? 'selected' : ''}>${v}</option>`).join('')}
            </select></label>
            <label>Priority <select name="priority">
              ${['must-read', 'skim', 'skip'].map((v) => `<option value="${v}" ${item.priority === v ? 'selected' : ''}>${v}</option>`).join('')}
            </select></label>
            <label>Subject <input name="subject" value="${esc(item.subject)}" /></label>
            <label class="chk"><input type="checkbox" name="maharashtra_flag" ${item.maharashtra_flag ? 'checked' : ''} /> Maharashtra</label>
          </div>

          <div class="lang-grid">
            ${(['en', 'hi', 'mr'] as const)
              .map((lang) => {
                const l = c[lang] ?? {};
                const len = String(l.summary ?? '').length + String(l.why_it_matters ?? '').length;
                return `<div class="lang-box">
                  <div class="lang-head">
                    <strong>${lang === 'en' ? 'English' : lang === 'hi' ? 'हिन्दी (Hindi)' : 'मराठी (Marathi)'}</strong>
                    <span class="counter ${len > 500 ? 'over' : ''}">${len}/500</span>
                  </div>
                  <input name="${lang}_title" placeholder="Headline" value="${esc(l.title)}" />
                  <textarea name="${lang}_summary" rows="3" placeholder="Summary" oninput="updateCount(this)">${esc(l.summary)}</textarea>
                  <textarea name="${lang}_why" rows="2" placeholder="Why it matters" oninput="updateCount(this)">${esc(l.why_it_matters)}</textarea>
                </div>`;
              })
              .join('')}
          </div>

          <div class="grid-2">
            <input name="image_url" placeholder="WebP Image URL (optional)" value="${esc(item.image_url)}" />
            <input name="image_credit" placeholder="Image credit (e.g. PIB India)" value="${esc(item.image_credit)}" />
          </div>
          <div class="grid-2" style="margin-top:8px">
            <label class="chk"><input type="checkbox" name="is_correction" ${item.is_correction ? 'checked' : ''} /> Mark Correction</label>
            <input name="correction_note" placeholder="Correction note (optional)" value="${esc(item.correction_note)}" />
          </div>
          <div class="actions">
            <button type="submit" name="action" value="approve" class="btn-ok">Approve & Publish</button>
            <button type="submit" name="action" value="save">Save Draft</button>
            <button type="submit" name="action" value="reject" class="btn-bad">Reject</button>
          </div>
        </form>
      </article>`;
    })
    .join('');

  return htmlResponse(`<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Shortlist Admin</title>
  <style>
    * { box-sizing: border-box; }
    body { font-family: system-ui, -apple-system, sans-serif; background: #FAF8F5; color: #18181B; max-width: 1120px; margin: 0 auto; padding: 20px; line-height: 1.45; }
    header { display: flex; flex-wrap: wrap; gap: 12px; align-items: center; justify-content: space-between; border-bottom: 1px solid #E4E1DA; padding-bottom: 14px; margin-bottom: 18px; }
    .brand { font-size: 18px; font-weight: 700; }
    .brand a { font-size: 13px; font-weight: 500; color: #52525B; margin-left: 10px; text-decoration: none; }
    .toolbar { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; }
    .tabs { display: flex; gap: 8px; margin-bottom: 18px; }
    .tabs a { padding: 8px 14px; border-radius: 999px; text-decoration: none; color: #18181B; background: #EFECE6; font-size: 14px; font-weight: 600; }
    .tabs a.active { background: #18181B; color: #fff; }
    .msg { background: #FEF3C7; border: 1px solid #F59E0B; padding: 10px 14px; border-radius: 8px; margin-bottom: 16px; font-size: 14px; }
    .card { background: #fff; border: 1px solid #E4E1DA; border-radius: 10px; padding: 18px; margin-bottom: 18px; }
    .card-head { margin-bottom: 12px; }
    .badges { display: flex; gap: 6px; margin-bottom: 6px; flex-wrap: wrap; }
    .pill { font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.04em; padding: 3px 8px; border-radius: 4px; background: #F4F4F5; color: #3F3F46; }
    .pill-must { background: #FEE2E2; color: #B83A24; }
    .pill-skim { background: #E0F2FE; color: #0369A1; }
    .pill-skip { background: #F4F4F5; color: #71717A; }
    .src-link { font-size: 16px; font-weight: 600; color: #18181B; text-decoration: none; }
    .src-link:hover { text-decoration: underline; color: #B83A24; }
    .err-box { display: flex; justify-content: space-between; align-items: center; gap: 12px; background: #FEF2F2; border: 1px solid #FECACA; color: #991B1B; padding: 10px 12px; border-radius: 8px; font-size: 13px; margin-bottom: 12px; }
    .grid-meta { display: grid; grid-template-columns: repeat(auto-fit, minmax(140px, 1fr)); gap: 10px; margin-bottom: 12px; align-items: end; }
    .grid-meta label { display: flex; flex-direction: column; gap: 4px; font-size: 12px; font-weight: 600; color: #52525B; }
    .grid-meta label.chk, .chk { flex-direction: row; align-items: center; gap: 6px; font-size: 13px; color: #18181B; padding-bottom: 6px; }
    .lang-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 12px; margin-bottom: 12px; }
    .lang-box { border: 1px solid #E4E1DA; border-radius: 8px; padding: 10px; background: #FAF8F5; }
    .lang-head { display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px; font-size: 13px; }
    .counter { font-size: 12px; color: #52525B; font-variant-numeric: tabular-nums; }
    .counter.over { color: #B83A24; font-weight: 700; }
    .grid-2 { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 10px; }
    input[type=text], input:not([type]), textarea, select { width: 100%; padding: 8px 10px; border: 1px solid #D4D4D8; border-radius: 6px; font-size: 14px; font-family: inherit; background: #fff; }
    .lang-box input, .lang-box textarea { margin-bottom: 6px; }
    .actions { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 14px; padding-top: 12px; border-top: 1px solid #EFECE6; }
    button { padding: 9px 16px; border-radius: 8px; border: 1px solid #D4D4D8; cursor: pointer; background: #fff; font-weight: 600; font-size: 14px; }
    .btn-ok { background: #1B6B4A; color: #fff; border-color: #1B6B4A; }
    .btn-bad { background: #B83A24; color: #fff; border-color: #B83A24; }
    .btn-retry { background: #991B1B; color: #fff; border: none; padding: 6px 12px; font-size: 12px; white-space: nowrap; }
  </style>
</head>
<body>
  <header>
    <div class="brand">Shortlist Admin <a href="/admin/logout">Logout</a></div>
    <div class="toolbar">
      <form method="POST" action="/admin/config" style="display:flex;gap:6px">
        <input name="gemini_model" value="${esc(currentModel)}" style="width:190px" title="Gemini model" />
        <button type="submit">Save Model</button>
      </form>
      <form method="POST" action="/admin/run-pipeline">
        <button type="submit" class="btn-ok">Run Pipeline Now</button>
      </form>
    </div>
  </header>
  ${msg ? `<div class="msg">${esc(msg)}</div>` : ''}
  <div class="tabs">
    <a href="/admin?tab=draft" class="${tab === 'draft' ? 'active' : ''}">Drafts (${counts.draft ?? 0})</a>
    <a href="/admin?tab=approved" class="${tab === 'approved' ? 'active' : ''}">Approved (${counts.approved ?? 0})</a>
    <a href="/admin?tab=rejected" class="${tab === 'rejected' ? 'active' : ''}">Rejected (${counts.rejected ?? 0})</a>
  </div>
  ${itemsHtml || '<p>No items in this tab.</p>'}
  <script>
    function updateCount(el) {
      const box = el.closest('.lang-box');
      const s = box.querySelector('textarea[name$="_summary"]').value.trim().length;
      const w = box.querySelector('textarea[name$="_why"]').value.trim().length;
      const c = box.querySelector('.counter');
      c.textContent = (s + w) + '/500';
      c.classList.toggle('over', s + w > 500);
    }
  </script>
</body>
</html>`);
}
