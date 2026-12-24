import assert from 'node:assert/strict';
import test from 'node:test';
import { parsePibRssXml } from '../src/adapters/pib.ts';
import {
  MAX_SUMMARY_PLUS_WHY_CHARS,
  validateEnrichedPayload,
} from '../src/ai/validator.ts';

function makeValidLocalized(langPrefix: string) {
  return {
    title: `${langPrefix} Headline`,
    summary: 'Short factual summary.',
    why_it_matters: 'Important for GS3 Economy.',
    recall_questions: [
      { q: 'Q1?', a: 'A1' },
      { q: 'Q2?', a: 'A2' },
      { q: 'Q3?', a: 'A3' },
    ],
    interview_questions: [
      { q: 'IQ1?', points: ['P1', 'P2'] },
      { q: 'IQ2?', points: ['P1', 'P2'] },
      { q: 'IQ3?', points: ['P1', 'P2'] },
      { q: 'IQ4?', points: ['P1', 'P2'] },
    ],
  };
}

function makeValidPayload() {
  return {
    exam: 'both',
    subject: 'Economy',
    paper: 'GS3',
    question_type: 'Policy Analysis',
    maharashtra_flag: false,
    priority: 'must-read',
    en: makeValidLocalized('EN'),
    hi: makeValidLocalized('HI'),
    mr: makeValidLocalized('MR'),
  };
}

test('validateEnrichedPayload accepts valid payload', () => {
  const res = validateEnrichedPayload(makeValidPayload());
  assert.equal(res.ok, true);
});

test('validateEnrichedPayload rejects summary + why_it_matters over 500 chars', () => {
  const payload = makeValidPayload();
  payload.mr.summary = 'a'.repeat(300);
  payload.mr.why_it_matters = 'b'.repeat(MAX_SUMMARY_PLUS_WHY_CHARS - 299);
  const res = validateEnrichedPayload(payload);
  assert.equal(res.ok, false);
  if (!res.ok) {
    assert.match(res.errors.join(' '), /mr: summary \+ why_it_matters/);
  }
});

test('validateEnrichedPayload rejects wrong question counts and bad enums', () => {
  const payload = makeValidPayload() as Record<string, any>;
  payload.exam = 'GATE';
  payload.en.recall_questions = [{ q: 'Only one', a: 'A' }];
  payload.hi.interview_questions = [{ q: 'Only one', points: ['P1'] }];

  const res = validateEnrichedPayload(payload);
  assert.equal(res.ok, false);
  if (!res.ok) {
    assert.ok(res.errors.some((e) => e.includes('exam:')));
    assert.ok(res.errors.some((e) => e.includes('en.recall_questions:')));
    assert.ok(res.errors.some((e) => e.includes('hi.interview_questions:')));
  }
});

test('parsePibRssXml extracts items and strips HTML entities', () => {
  const sampleXml = `<?xml version="1.0" encoding="utf-8"?>
  <rss version="2.0"><channel>
    <item>
      <title>Cabinet approves &amp; launches Solar Mission</title>
      <link>https://www.pib.gov.in/PressReleasePage.aspx?PRID=12345</link>
      <description>&lt;p&gt;The Union Cabinet approved the scheme.&lt;/p&gt;</description>
      <pubDate>Thu, 24 Dec 2026 10:00:00 GMT</pubDate>
    </item>
  </channel></rss>`;

  const items = parsePibRssXml(sampleXml);
  assert.equal(items.length, 1);
  assert.equal(items[0].source_id, 'pib');
  assert.equal(items[0].source_title, 'Cabinet approves & launches Solar Mission');
  assert.equal(items[0].raw_excerpt, 'The Union Cabinet approved the scheme.');
});
