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

function htmlResponse(body: string, status = 200, headers?: Record<string, string>): Response {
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
  <title>Shortlist Admin — Login</title>
  <style>
    body { font-family: system-ui, sans-serif; background: #FAF8F5; color: #18181B; display: grid; place-items: center; min-height: 100vh; margin: 0; }
    .card { background: #fff; border: 1px solid #E4E4E7; border-radius: 8px; padding: 24px; width: 100%; max-width: 340px; }
    h1 { font-size: 18px; margin: 0 0 12px; }
    input, button { width: 100%; padding: 10px 12px; font-size: 15px; border-radius: 6px; box-sizing: border-box; }
    input { border: 1px solid #D4D4D8; margin-bottom: 12px; }
    button { background: #B83A24; color: #fff; border: none; cursor: pointer; font-weight: 600; }
    .err { color: #B83A24; font-size: 13px; margin-bottom: 10px; }
  </style>
</head>
<body>
  <form class="card" method="POST" action="/admin/login">
    <h1>Shortlist Admin</h1>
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

  // Dashboard GET /admin
  const tab = url.searchParams.get('tab') || 'draft';
  const msg = url.searchParams.get('msg') || '';
  const modelRow = await env.DB.prepare("SELECT value FROM config WHERE key = 'gemini_model'")
    .first<{ value: string }>();
  const currentModel = modelRow?.value ?? 'gemini-3.5-flash-lite';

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
      return `<form class="item" method="POST" action="/admin/item/${esc(item.id)}">
        <div class="meta">
          <strong>${esc(item.source_id.toUpperCase())}</strong> ·
          <a href="${esc(item.source_url)}" target="_blank" rel="noreferrer">${esc(item.source_title)}</a>
          ${item.ai_error ? `<div class="err">AI Error: ${esc(item.ai_error)}</div>` : ''}
        </div>
        <div class="row">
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
          <label><input type="checkbox" name="maharashtra_flag" ${item.maharashtra_flag ? 'checked' : ''} /> MH</label>
        </div>
        ${(['en', 'hi', 'mr'] as const)
          .map((lang) => {
            const l = c[lang] ?? {};
            const len = String(l.summary ?? '').length + String(l.why_it_matters ?? '').length;
            return `<fieldset>
              <legend>${lang.toUpperCase()} (<span class="${len > 500 ? 'err' : ''}">${len}/500</span> chars)</legend>
              <input name="${lang}_title" placeholder="Title" value="${esc(l.title)}" />
              <textarea name="${lang}_summary" rows="2" placeholder="Summary">${esc(l.summary)}</textarea>
              <textarea name="${lang}_why" rows="2" placeholder="Why it matters">${esc(l.why_it_matters)}</textarea>
            </fieldset>`;
          })
          .join('')}
        <div class="row">
          <input name="image_url" placeholder="WebP Image URL (or blank for category fallback)" value="${esc(item.image_url)}" />
          <input name="image_credit" placeholder="Image credit (e.g. PIB India)" value="${esc(item.image_credit)}" />
        </div>
        <div class="row">
          <label><input type="checkbox" name="is_correction" ${item.is_correction ? 'checked' : ''} /> Mark Correction</label>
          <input name="correction_note" placeholder="Correction note" value="${esc(item.correction_note)}" />
        </div>
        <div class="actions">
          <button type="submit" name="action" value="approve" class="btn-ok">Approve</button>
          <button type="submit" name="action" value="save">Save Draft</button>
          <button type="submit" name="action" value="reject" class="btn-bad">Reject</button>
        </div>
      </form>`;
    })
    .join('');

  return htmlResponse(`<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Shortlist Admin</title>
  <style>
    body { font-family: system-ui, sans-serif; background: #FAF8F5; color: #18181B; max-width: 960px; margin: 0 auto; padding: 16px; }
    header { display: flex; flex-wrap: wrap; gap: 12px; align-items: center; justify-content: space-between; border-bottom: 1px solid #E4E4E7; padding-bottom: 12px; margin-bottom: 16px; }
    .tabs a { margin-right: 12px; text-decoration: none; color: #18181B; font-weight: 600; }
    .tabs a.active { color: #B83A24; border-bottom: 2px solid #B83A24; }
    .msg { background: #FEF3C7; padding: 8px 12px; border-radius: 6px; margin-bottom: 12px; }
    .item { background: #fff; border: 1px solid #E4E4E7; border-radius: 8px; padding: 16px; margin-bottom: 16px; }
    .row { display: flex; flex-wrap: wrap; gap: 8px; margin: 8px 0; align-items: center; }
    fieldset { border: 1px solid #E4E4E7; border-radius: 6px; margin: 8px 0; padding: 8px; }
    input[type=text], input:not([type]), textarea, select { padding: 6px 8px; border: 1px solid #D4D4D8; border-radius: 4px; font-size: 14px; }
    fieldset input, fieldset textarea { width: 100%; box-sizing: border-box; margin-bottom: 6px; }
    button { padding: 8px 14px; border-radius: 6px; border: 1px solid #D4D4D8; cursor: pointer; background: #fff; }
    .btn-ok { background: #1B6B4A; color: #fff; border-color: #1B6B4A; }
    .btn-bad { background: #B83A24; color: #fff; border-color: #B83A24; }
    .err { color: #B83A24; font-weight: 600; }
  </style>
</head>
<body>
  <header>
    <div><strong>Shortlist Admin</strong> · <a href="/admin/logout">Logout</a></div>
    <form method="POST" action="/admin/config" style="display:flex;gap:6px">
      <input name="gemini_model" value="${esc(currentModel)}" title="Gemini model" />
      <button type="submit">Save Model</button>
    </form>
    <form method="POST" action="/admin/run-pipeline">
      <button type="submit" class="btn-ok">Run Pipeline Now</button>
    </form>
  </header>
  ${msg ? `<div class="msg">${esc(msg)}</div>` : ''}
  <div class="tabs">
    <a href="/admin?tab=draft" class="${tab === 'draft' ? 'active' : ''}">Drafts</a>
    <a href="/admin?tab=approved" class="${tab === 'approved' ? 'active' : ''}">Approved</a>
    <a href="/admin?tab=rejected" class="${tab === 'rejected' ? 'active' : ''}">Rejected</a>
  </div>
  <div style="margin-top:16px">
    ${itemsHtml || '<p>No items in this tab.</p>'}
  </div>
</body>
</html>`);
}
