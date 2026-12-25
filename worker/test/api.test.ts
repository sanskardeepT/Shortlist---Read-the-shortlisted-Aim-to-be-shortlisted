import assert from 'node:assert/strict';
import test from 'node:test';
import { handleApiRequest } from '../src/routes/api.ts';
import type { Env } from '../src/types.ts';

function createMockEnv(overrides?: {
  inviteActive?: number;
  deviceCount?: number;
  deviceCap?: string;
}): Env {
  const inviteActive = overrides?.inviteActive ?? 1;
  const deviceCount = overrides?.deviceCount ?? 0;
  const deviceCap = overrides?.deviceCap ?? '15';

  const sampleContent = JSON.stringify({
    en: {
      title: 'Maharashtra Solar Policy',
      summary: 'State cabinet cleared solar feeder scheme.',
      why_it_matters: 'Important for MPSC GS3 Energy.',
      recall_questions: [
        { q: 'Q1', a: 'A1' },
        { q: 'Q2', a: 'A2' },
        { q: 'Q3', a: 'A3' },
      ],
      interview_questions: [
        { q: 'IQ1', points: ['P1'] },
        { q: 'IQ2', points: ['P2'] },
        { q: 'IQ3', points: ['P3'] },
        { q: 'IQ4', points: ['P4'] },
      ],
    },
    hi: {
      title: 'महाराष्ट्र सौर नीति',
      summary: 'कैबिनेट ने सौर फीडर योजना को मंजूरी दी।',
      why_it_matters: 'MPSC GS3 ऊर्जा के लिए महत्वपूर्ण।',
      recall_questions: [],
      interview_questions: [],
    },
    mr: {
      title: 'महाराष्ट्र सौर धोरण',
      summary: 'मंत्रिमंडळाने सौर फीडर योजनेस मंजुरी दिली.',
      why_it_matters: 'MPSC GS3 ऊर्जेसाठी महत्त्वाचे.',
      recall_questions: [],
      interview_questions: [],
    },
  });

  const mockDb = {
    prepare(sql: string) {
      return {
        bind(..._args: unknown[]) {
          return this;
        },
        async first<T = unknown>() {
          if (sql.includes('FROM invite_codes')) {
            if (inviteActive === 0) return null as T;
            return {
              code: 'SHORTLIST2026',
              max_uses: 100,
              used_count: 1,
              active: inviteActive,
            } as T;
          }
          if (sql.includes('FROM chat_usage WHERE id')) {
            return { count: deviceCount } as T;
          }
          if (sql.includes('SUM(count)')) {
            return { total: deviceCount } as T;
          }
          return null as T;
        },
        async all<T = unknown>() {
          if (sql.includes('FROM config WHERE key IN')) {
            return {
              results: [
                { key: 'gemini_model', value: 'gemini-3.5-flash-lite' },
                { key: 'daily_device_chat_cap', value: deviceCap },
                { key: 'daily_global_chat_cap', value: '500' },
              ] as T[],
            };
          }
          if (sql.includes('FROM news_items')) {
            return {
              results: [
                {
                  id: 'n1',
                  source_id: 'pib',
                  source_url: 'https://pib.gov.in/1',
                  published_at: '2026-12-25T06:00:00Z',
                  exam: 'both',
                  subject: 'Energy',
                  paper: 'GS3',
                  question_type: 'Scheme',
                  maharashtra_flag: 1,
                  priority: 'must-read',
                  content_json: sampleContent,
                  image_url: null,
                  image_credit: null,
                  is_correction: 0,
                  correction_note: null,
                },
              ] as T[],
            };
          }
          return { results: [] as T[] };
        },
        async run() {
          return { success: true };
        },
      };
    },
  } as unknown as D1Database;

  return {
    DB: mockDb,
    GEMINI_API_KEY: 'test-key',
    ADMIN_PASSWORD: '1921',
  };
}

test('GET /api/health returns ok:true', async () => {
  const res = await handleApiRequest(
    new Request('https://example.com/api/health'),
    createMockEnv(),
  );
  assert.equal(res.status, 200);
  const body = (await res.json()) as { ok: boolean };
  assert.equal(body.ok, true);
});

test('POST /api/verify-invite accepts active code and rejects missing code', async () => {
  const okRes = await handleApiRequest(
    new Request('https://example.com/api/verify-invite', {
      method: 'POST',
      body: JSON.stringify({ code: 'SHORTLIST2026' }),
    }),
    createMockEnv({ inviteActive: 1 }),
  );
  assert.equal(okRes.status, 200);

  const badRes = await handleApiRequest(
    new Request('https://example.com/api/verify-invite', {
      method: 'POST',
      body: JSON.stringify({ code: 'BAD' }),
    }),
    createMockEnv({ inviteActive: 0 }),
  );
  assert.equal(badRes.status, 403);
});

test('GET /api/feed returns localized Marathi items', async () => {
  const res = await handleApiRequest(
    new Request('https://example.com/api/feed?lang=mr&state=Maharashtra'),
    createMockEnv(),
  );
  assert.equal(res.status, 200);
  const body = (await res.json()) as { items: Array<{ title: string }> };
  assert.equal(body.items.length, 1);
  assert.equal(body.items[0].title, 'महाराष्ट्र सौर धोरण');
});

test('POST /api/discuss enforces daily device cap and returns fallback:true', async () => {
  const res = await handleApiRequest(
    new Request('https://example.com/api/discuss', {
      method: 'POST',
      body: JSON.stringify({
        invite_code: 'SHORTLIST2026',
        device_id: 'dev1',
        news_id: 'n1',
        lang: 'en',
        message: 'My answer',
      }),
    }),
    createMockEnv({ deviceCount: 15, deviceCap: '15' }),
  );
  assert.equal(res.status, 429);
  const body = (await res.json()) as { ok: boolean; fallback: boolean };
  assert.equal(body.ok, false);
  assert.equal(body.fallback, true);
});
