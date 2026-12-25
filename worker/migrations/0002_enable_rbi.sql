UPDATE config
SET value = '{"pib":true,"rbi":true,"isro":false,"mahasamvad":false}',
    updated_at = datetime('now')
WHERE key = 'source_flags';
