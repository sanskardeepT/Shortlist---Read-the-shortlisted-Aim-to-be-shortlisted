import { SOURCE_ADAPTERS } from '../adapters/registry.ts';
import { enrichNewsItem } from '../ai/gemini.ts';
import type { Env, RawNewsItem, SourceFlags } from '../types.ts';

export interface PipelineSummary {
  fetched: number;
  inserted: number;
  skippedDuplicates: number;
  aiFailures: number;
  adapterErrors: string[];
}

async function getConfigValue(db: D1Database, key: string, fallback: string): Promise<string> {
  const row = await db
    .prepare('SELECT value FROM config WHERE key = ?')
    .bind(key)
    .first<{ value: string }>();
  return row?.value ?? fallback;
}

export async function runPipeline(env: Env): Promise<PipelineSummary> {
  const model = await getConfigValue(env.DB, 'gemini_model', 'gemini-3.5-flash-lite');
  const autoApprove =
    (await getConfigValue(env.DB, 'auto_approve', '1')) === '1';
  const flagsRaw = await getConfigValue(env.DB, 'source_flags', '{"pib":true}');
  let flags: SourceFlags = { pib: true };
  try {
    flags = JSON.parse(flagsRaw) as SourceFlags;
  } catch {
    flags = { pib: true };
  }

  const enabledAdapters = SOURCE_ADAPTERS.filter((a) =>
    flags[a.id] !== undefined ? flags[a.id] : a.defaultEnabled,
  );

  const results = await Promise.allSettled(enabledAdapters.map((a) => a.fetchItems()));
  const rawItems: RawNewsItem[] = [];
  const adapterErrors: string[] = [];

  results.forEach((res, idx) => {
    const adapter = enabledAdapters[idx];
    if (res.status === 'fulfilled') {
      rawItems.push(...res.value);
    } else {
      adapterErrors.push(`${adapter.id}: ${String(res.reason)}`);
    }
  });

  let inserted = 0;
  let skippedDuplicates = 0;
  let aiFailures = 0;

  for (const item of rawItems) {
    const existing = await env.DB.prepare('SELECT id FROM news_items WHERE source_url = ?')
      .bind(item.source_url)
      .first<{ id: string }>();

    if (existing) {
      skippedDuplicates++;
      continue;
    }

    const enriched = await enrichNewsItem(env.GEMINI_API_KEY, model, item);
    const id = crypto.randomUUID();

    if (enriched.ok) {
      const d = enriched.data;
      const contentJson = JSON.stringify({ en: d.en, hi: d.hi, mr: d.mr });
      const status =
        autoApprove && d.priority !== 'skip' ? 'approved' : 'draft';
      const approvedAt = status === 'approved' ? new Date().toISOString() : null;
      await env.DB.prepare(
        `INSERT INTO news_items (
          id, source_id, source_url, source_title, published_at, status,
          exam, subject, paper, question_type, maharashtra_flag, priority,
          content_json, raw_excerpt, approved_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      )
        .bind(
          id,
          item.source_id,
          item.source_url,
          item.source_title,
          item.published_at,
          status,
          d.exam,
          d.subject,
          d.paper,
          d.question_type,
          d.maharashtra_flag ? 1 : 0,
          d.priority,
          contentJson,
          item.raw_excerpt,
          approvedAt,
        )
        .run();
      inserted++;
    } else {
      aiFailures++;
      await env.DB.prepare(
        `INSERT INTO news_items (
          id, source_id, source_url, source_title, published_at, status,
          raw_excerpt, ai_error
        ) VALUES (?, ?, ?, ?, ?, 'draft', ?, ?)`,
      )
        .bind(
          id,
          item.source_id,
          item.source_url,
          item.source_title,
          item.published_at,
          item.raw_excerpt,
          enriched.error.slice(0, 500),
        )
        .run();
      inserted++;
    }
  }

  if (inserted > 0) {
    await env.DB.prepare('INSERT INTO admin_alerts (id, message) VALUES (?, ?)')
      .bind(
        crypto.randomUUID(),
        `${inserted} new draft item(s) added (${aiFailures} AI error(s)).`,
      )
      .run();
  }

  return {
    fetched: rawItems.length,
    inserted,
    skippedDuplicates,
    aiFailures,
    adapterErrors,
  };
}
