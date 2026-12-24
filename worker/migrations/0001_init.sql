-- Initial D1 schema for Shortlist

CREATE TABLE IF NOT EXISTS config (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL,
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

INSERT OR IGNORE INTO config (key, value) VALUES
  ('gemini_model', 'gemini-3.5-flash-lite'),
  ('daily_global_chat_cap', '500'),
  ('daily_device_chat_cap', '15'),
  ('target_daily_items', '12'),
  ('source_flags', '{"pib":true,"rbi":false,"isro":false,"mahasamvad":false}');

CREATE TABLE IF NOT EXISTS invite_codes (
  code TEXT PRIMARY KEY,
  max_uses INTEGER NOT NULL DEFAULT 100,
  used_count INTEGER NOT NULL DEFAULT 0,
  active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

INSERT OR IGNORE INTO invite_codes (code, max_uses, used_count, active) VALUES
  ('SHORTLIST2026', 100, 0, 1);

CREATE TABLE IF NOT EXISTS news_items (
  id TEXT PRIMARY KEY,
  source_id TEXT NOT NULL,
  source_url TEXT NOT NULL UNIQUE,
  source_title TEXT NOT NULL,
  published_at TEXT NOT NULL,
  fetched_at TEXT NOT NULL DEFAULT (datetime('now')),
  status TEXT NOT NULL DEFAULT 'draft', -- draft | approved | rejected
  exam TEXT,                            -- UPSC | MPSC | both
  subject TEXT,
  paper TEXT,                           -- Prelims | GS1 | GS2 | GS3 | GS4 | Essay | Interview
  question_type TEXT,
  maharashtra_flag INTEGER NOT NULL DEFAULT 0,
  priority TEXT,                        -- must-read | skim | skip
  content_json TEXT,                    -- { en, hi, mr }
  image_url TEXT,
  image_credit TEXT,
  is_correction INTEGER NOT NULL DEFAULT 0,
  correction_note TEXT,
  raw_excerpt TEXT,
  ai_error TEXT,
  approved_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_news_status_published ON news_items(status, published_at DESC);
CREATE INDEX IF NOT EXISTS idx_news_source_url ON news_items(source_url);

CREATE TABLE IF NOT EXISTS reports (
  id TEXT PRIMARY KEY,
  news_id TEXT NOT NULL,
  device_id TEXT,
  reason TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS admin_alerts (
  id TEXT PRIMARY KEY,
  message TEXT NOT NULL,
  seen INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS chat_usage (
  id TEXT PRIMARY KEY,
  device_id TEXT NOT NULL,
  date_ist TEXT NOT NULL,
  count INTEGER NOT NULL DEFAULT 0
);
