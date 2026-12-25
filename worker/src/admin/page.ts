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
  <title>Shortlist Admin</title>
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; background: #F7F7F5; color: #111; display: grid; place-items: center; min-height: 100vh; margin: 0; padding: 16px; }
    .card { background: #fff; border: 1px solid #E5E5E0; border-radius: 12px; padding: 28px; width: 100%; max-width: 340px; }
    h1 { font-size: 18px; margin: 0 0 4px; }
    p { font-size: 13px; color: #666; margin: 0 0 18px; }
    input, button { width: 100%; padding: 10px 12px; font-size: 14px; border-radius: 8px; box-sizing: border-box; }
    input { border: 1px solid #D4D4D8; margin-bottom: 12px; }
    button { background: #111; color: #fff; border: none; cursor: pointer; font-weight: 600; }
    .err { color: #B83A24; font-size: 13px; margin-bottom: 10px; }
  </style>
</head>
<body>
  <form class="card" method="POST" action="/admin/login">
    <h1>Shortlist</h1>
    <p>Admin workspace</p>
    ${error ? `<div class="err">${esc(error)}</div>` : ''}
    <input type="password" name="password" placeholder="Password" required autofocus>
    <button type="submit">Continue</button>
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
      ? ` | ${summary.adapterErrors.join('; ')}`
      : '';
    return new Response(null, {
      status: 303,
      headers: {
        Location: `/admin?msg=${encodeURIComponent(
          `Fetched ${summary.fetched}, added ${summary.inserted}, ${summary.skippedDuplicates} duplicates, ${summary.aiFailures} AI errors${errNote}`,
        )}`,
      },
    });
  }

  const quickMatch = path.match(/^\/admin\/quick\/([^/]+)\/(approve|reject)$/);
  if (quickMatch && request.method === 'POST') {
    const [, id, act] = quickMatch;
    const status = act === 'approve' ? 'approved' : 'rejected';
    await env.DB.prepare(
      `UPDATE news_items SET status = ?, approved_at = COALESCE(approved_at, ?) WHERE id = ?`,
    )
      .bind(status, status === 'approved' ? new Date().toISOString() : null, id)
      .run();
    return new Response(null, {
      status: 303,
      headers: { Location: `/admin?tab=${status === 'approved' ? 'approved' : 'draft'}&msg=Marked+${status}` },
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
      const status = d.priority !== 'skip' ? 'approved' : 'draft';
      await env.DB.prepare(
        `UPDATE news_items SET
          status = ?, approved_at = COALESCE(approved_at, ?),
          exam = ?, subject = ?, paper = ?, question_type = ?,
          maharashtra_flag = ?, priority = ?,
          content_json = ?, ai_error = NULL
        WHERE id = ?`,
      )
        .bind(
          status,
          status === 'approved' ? new Date().toISOString() : null,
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
        headers: { Location: '/admin?tab=approved&msg=Retried+and+auto-approved' },
      });
    }

    await env.DB.prepare('UPDATE news_items SET ai_error = ? WHERE id = ?')
      .bind(enriched.error.slice(0, 500), id)
      .run();
    return new Response(null, {
      status: 303,
      headers: {
        Location: `/admin?msg=${encodeURIComponent(`Retry failed: ${enriched.error.slice(0, 100)}`)}`,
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
      headers: { Location: '/admin?msg=Saved' },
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
        status = ?, exam = ?, subject = ?, paper = ?, priority = ?,
        maharashtra_flag = ?, image_url = ?, image_credit = ?,
        is_correction = ?, correction_note = ?, content_json = ?,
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
          pushNote = res.sent ? ' (Push sent)' : '';
          break;
        }
      }
    }

    return new Response(null, {
      status: 303,
      headers: { Location: `/admin?tab=${status}&msg=${encodeURIComponent(`Item ${status}${pushNote}`)}` },
    });
  }

  const tab = url.searchParams.get('tab') || 'approved';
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
      const enTitle = c.en?.title || item.source_title;
      const enSummary = c.en?.summary || '';
      const dotClass =
        item.priority === 'must-read'
          ? 'dot-must'
          : item.priority === 'skip'
            ? 'dot-skip'
            : 'dot-skim';

      return `<div class="row-card">
        <div class="row-top">
          <div class="row-main">
            <div class="meta-line">
              <span class="dot ${dotClass}"></span>
              <span class="tag">${esc(item.priority || 'draft')}</span>
              ${item.paper ? `<span class="tag">${esc(item.paper)}</span>` : ''}
              ${item.subject ? `<span class="tag">${esc(item.subject)}</span>` : ''}
              ${item.maharashtra_flag ? `<span class="tag tag-mh">MH</span>` : ''}
              <a class="ext" href="${esc(item.source_url)}" target="_blank" rel="noreferrer">PIB ↗</a>
            </div>
            <div class="headline">${esc(enTitle)}</div>
            ${enSummary ? `<div class="preview">${esc(enSummary)}</div>` : ''}
            ${item.ai_error ? `<div class="err-line">${esc(item.ai_error)}</div>` : ''}
          </div>
          <div class="row-btns">
            ${
              item.ai_error
                ? `<form method="POST" action="/admin/retry/${esc(item.id)}"><button class="btn-dark" type="submit">Retry AI</button></form>`
                : tab !== 'approved'
                  ? `<form method="POST" action="/admin/quick/${esc(item.id)}/approve"><button class="btn-ok" type="submit">Approve</button></form>`
                  : ''
            }
            ${
              tab !== 'rejected'
                ? `<form method="POST" action="/admin/quick/${esc(item.id)}/reject"><button class="btn-ghost" type="submit">Reject</button></form>`
                : ''
            }
            <button type="button" class="btn-ghost" onclick="toggleEdit('${esc(item.id)}')">Edit</button>
          </div>
        </div>

        <form id="edit-${esc(item.id)}" class="drawer" method="POST" action="/admin/item/${esc(item.id)}" hidden>
          <div class="edit-meta">
            <select name="exam">${['UPSC', 'MPSC', 'both'].map((v) => `<option value="${v}" ${item.exam === v ? 'selected' : ''}>${v}</option>`).join('')}</select>
            <select name="paper">${['Prelims', 'GS1', 'GS2', 'GS3', 'GS4', 'Essay', 'Interview'].map((v) => `<option value="${v}" ${item.paper === v ? 'selected' : ''}>${v}</option>`).join('')}</select>
            <select name="priority">${['must-read', 'skim', 'skip'].map((v) => `<option value="${v}" ${item.priority === v ? 'selected' : ''}>${v}</option>`).join('')}</select>
            <input name="subject" placeholder="Subject" value="${esc(item.subject)}" />
            <label class="chk"><input type="checkbox" name="maharashtra_flag" ${item.maharashtra_flag ? 'checked' : ''} /> MH</label>
          </div>

          <div class="ltabs">
            <button type="button" class="ltab active" onclick="showLang('${esc(item.id)}','en',this)">EN</button>
            <button type="button" class="ltab" onclick="showLang('${esc(item.id)}','hi',this)">HI</button>
            <button type="button" class="ltab" onclick="showLang('${esc(item.id)}','mr',this)">MR</button>
          </div>

          ${(['en', 'hi', 'mr'] as const)
            .map((lang, i) => {
              const l = c[lang] ?? {};
              const len = String(l.summary ?? '').length + String(l.why_it_matters ?? '').length;
              return `<div class="lpanel" data-item="${esc(item.id)}" data-lang="${lang}" ${i > 0 ? 'hidden' : ''}>
                <div class="lhead"><span>${lang.toUpperCase()}</span><span class="cnt ${len > 500 ? 'over' : ''}">${len}/500</span></div>
                <input name="${lang}_title" placeholder="Headline" value="${esc(l.title)}" />
                <textarea name="${lang}_summary" rows="2" placeholder="Summary" oninput="cnt(this)">${esc(l.summary)}</textarea>
                <textarea name="${lang}_why" rows="2" placeholder="Why it matters" oninput="cnt(this)">${esc(l.why_it_matters)}</textarea>
              </div>`;
            })
            .join('')}

          <div class="edit-foot">
            <input name="image_url" placeholder="WebP Image URL" value="${esc(item.image_url)}" />
            <input name="image_credit" placeholder="Image credit" value="${esc(item.image_credit)}" />
            <button type="submit" name="action" value="approve" class="btn-ok">Save & Approve</button>
          </div>
        </form>
      </div>`;
    })
    .join('');

  return htmlResponse(`<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Shortlist Admin</title>
  <style>
    * { box-sizing: border-box; }
    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; background: #F7F7F5; color: #18181B; max-width: 880px; margin: 0 auto; padding: 20px 16px; }
    header { display: flex; flex-wrap: wrap; gap: 10px; align-items: center; justify-content: space-between; margin-bottom: 18px; }
    .brand { font-size: 17px; font-weight: 700; display: flex; align-items: center; gap: 10px; }
    .brand a { font-size: 12px; color: #71717A; text-decoration: none; font-weight: 500; }
    .tools { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; }
    .tabs { display: flex; gap: 6px; border-bottom: 1px solid #E5E5E0; padding-bottom: 10px; margin-bottom: 14px; }
    .tabs a { padding: 6px 12px; border-radius: 6px; text-decoration: none; color: #52525B; font-size: 13px; font-weight: 600; }
    .tabs a.active { background: #18181B; color: #fff; }
    .msg { background: #FEF3C7; padding: 8px 12px; border-radius: 8px; font-size: 13px; margin-bottom: 14px; }
    .row-card { background: #fff; border: 1px solid #E5E5E0; border-radius: 10px; padding: 14px 16px; margin-bottom: 10px; }
    .row-top { display: flex; justify-content: space-between; gap: 14px; align-items: flex-start; }
    .row-main { flex: 1; min-width: 0; }
    .meta-line { display: flex; align-items: center; gap: 6px; flex-wrap: wrap; margin-bottom: 5px; }
    .dot { width: 8px; height: 8px; border-radius: 50%; display: inline-block; }
    .dot-must { background: #B83A24; }
    .dot-skim { background: #0284C7; }
    .dot-skip { background: #A1A1AA; }
    .tag { font-size: 11px; font-weight: 600; color: #52525B; background: #F4F4F5; padding: 2px 7px; border-radius: 4px; text-transform: uppercase; }
    .tag-mh { color: #B83A24; background: #FEE2E2; }
    .ext { font-size: 11px; color: #71717A; text-decoration: none; margin-left: auto; }
    .headline { font-size: 15px; font-weight: 600; color: #18181B; margin-bottom: 3px; }
    .preview { font-size: 13px; color: #52525B; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
    .err-line { font-size: 12px; color: #B83A24; margin-top: 6px; }
    .row-btns { display: flex; gap: 6px; flex-shrink: 0; }
    button { padding: 6px 11px; border-radius: 6px; font-size: 12px; font-weight: 600; cursor: pointer; border: 1px solid #E4E4E7; background: #fff; color: #18181B; }
    .btn-ok { background: #1B6B4A; color: #fff; border-color: #1B6B4A; }
    .btn-dark { background: #18181B; color: #fff; border-color: #18181B; }
    .btn-ghost:hover { background: #F4F4F5; }
    .drawer { margin-top: 12px; padding-top: 12px; border-top: 1px solid #F0EFEA; }
    .edit-meta { display: grid; grid-template-columns: repeat(auto-fit, minmax(110px, 1fr)); gap: 8px; margin-bottom: 10px; align-items: center; }
    .chk { font-size: 12px; display: flex; align-items: center; gap: 4px; }
    .ltabs { display: flex; gap: 4px; margin-bottom: 8px; }
    .ltab.active { background: #18181B; color: #fff; border-color: #18181B; }
    .lhead { display: flex; justify-content: space-between; font-size: 11px; font-weight: 700; color: #71717A; margin-bottom: 4px; }
    .cnt.over { color: #B83A24; }
    input:not([type=checkbox]), textarea, select { width: 100%; padding: 7px 9px; border: 1px solid #E4E4E7; border-radius: 6px; font-size: 13px; font-family: inherit; margin-bottom: 6px; }
    .edit-foot { display: grid; grid-template-columns: 1fr 1fr auto; gap: 8px; align-items: start; margin-top: 6px; }
    @media (max-width: 640px) { .row-top { flex-direction: column; } .edit-foot { grid-template-columns: 1fr; } }
  </style>
</head>
<body>
  <header>
    <div class="brand">Shortlist <a href="/admin/logout">Logout</a></div>
    <div class="tools">
      <form method="POST" action="/admin/config" style="display:flex;gap:6px">
        <input name="gemini_model" value="${esc(currentModel)}" style="width:170px;margin:0" />
        <button type="submit">Model</button>
      </form>
      <form method="POST" action="/admin/run-pipeline">
        <button type="submit" class="btn-dark">Fetch Now</button>
      </form>
    </div>
  </header>
  ${msg ? `<div class="msg">${esc(msg)}</div>` : ''}
  <div class="tabs">
    <a href="/admin?tab=approved" class="${tab === 'approved' ? 'active' : ''}">Approved (${counts.approved ?? 0})</a>
    <a href="/admin?tab=draft" class="${tab === 'draft' ? 'active' : ''}">Needs Review (${counts.draft ?? 0})</a>
    <a href="/admin?tab=rejected" class="${tab === 'rejected' ? 'active' : ''}">Rejected (${counts.rejected ?? 0})</a>
  </div>
  ${itemsHtml || '<p style="color:#71717A;font-size:14px">Nothing here.</p>'}
  <script>
    function toggleEdit(id) {
      const el = document.getElementById('edit-' + id);
      el.hidden = !el.hidden;
    }
    function showLang(id, lang, btn) {
      document.querySelectorAll('.lpanel[data-item="' + id + '"]').forEach(p => {
        p.hidden = p.dataset.lang !== lang;
      });
      btn.parentElement.querySelectorAll('.ltab').forEach(b => b.classList.remove('active'));
      btn.classList.add('active');
    }
    function cnt(el) {
      const p = el.closest('.lpanel');
      const s = p.querySelector('textarea[name$="_summary"]').value.trim().length;
      const w = p.querySelector('textarea[name$="_why"]').value.trim().length;
      const c = p.querySelector('.cnt');
      c.textContent = (s + w) + '/500';
      c.classList.toggle('over', s + w > 500);
    }
  </script>
</body>
</html>`);
}
