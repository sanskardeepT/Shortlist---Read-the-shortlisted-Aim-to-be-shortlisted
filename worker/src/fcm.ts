import type { Env } from './types.ts';

interface ServiceAccount {
  client_email: string;
  private_key: string;
  project_id: string;
}

function getIstDateAndHour(): { dateIst: string; hourIst: number } {
  const istMs = Date.now() + 5.5 * 60 * 60 * 1000;
  const d = new Date(istMs);
  return {
    dateIst: d.toISOString().slice(0, 10),
    hourIst: d.getUTCHours(),
  };
}

function base64Url(input: ArrayBuffer | string): string {
  const bytes =
    typeof input === 'string' ? new TextEncoder().encode(input) : new Uint8Array(input);
  let bin = '';
  for (const b of bytes) bin += String.fromCharCode(b);
  return btoa(bin).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

async function getFcmAccessToken(sa: ServiceAccount): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const header = base64Url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claim = base64Url(
    JSON.stringify({
      iss: sa.client_email,
      scope: 'https://www.googleapis.com/auth/firebase.messaging',
      aud: 'https://oauth2.googleapis.com/token',
      exp: now + 3600,
      iat: now,
    }),
  );

  const pem = sa.private_key
    .replace(/-----BEGIN PRIVATE KEY-----/, '')
    .replace(/-----END PRIVATE KEY-----/, '')
    .replace(/\s+/g, '');
  const keyBuf = Uint8Array.from(atob(pem), (c) => c.charCodeAt(0));
  const key = await crypto.subtle.importKey(
    'pkcs8',
    keyBuf.buffer,
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  );

  const sig = await crypto.subtle.sign(
    'RSASSA-PKCS1-v1_5',
    key,
    new TextEncoder().encode(`${header}.${claim}`),
  );
  const jwt = `${header}.${claim}.${base64Url(sig)}`;

  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: `grant_type=urn:ietf:params:oauth:grant-type:jwt-bearer&assertion=${jwt}`,
  });
  const data = (await res.json()) as { access_token?: string };
  if (!data.access_token) throw new Error('FCM OAuth token exchange failed');
  return data.access_token;
}

export async function sendMustReadPush(
  env: Env,
  params: { newsId: string; exam: string; title: string; lang: string },
): Promise<{ sent: boolean; reason?: string }> {
  if (!env.FCM_SERVICE_ACCOUNT_JSON) {
    return { sent: false, reason: 'FCM secret not configured' };
  }

  const { dateIst, hourIst } = getIstDateAndHour();
  // Quiet hours: 10 PM (22) to 7 AM (7) IST
  if (hourIst >= 22 || hourIst < 7) {
    return { sent: false, reason: 'Quiet hours (10 PM - 7 AM IST)' };
  }

  const capKey = `push_count_${dateIst}`;
  const countRow = await env.DB.prepare('SELECT value FROM config WHERE key = ?')
    .bind(capKey)
    .first<{ value: string }>();
  const currentCount = Number(countRow?.value ?? '0');
  if (currentCount >= 3) {
    return { sent: false, reason: 'Daily max 3 pushes reached' };
  }

  const sa = JSON.parse(env.FCM_SERVICE_ACCOUNT_JSON) as ServiceAccount;
  const token = await getFcmAccessToken(sa);
  const topics =
    params.exam === 'both'
      ? [`news_upsc_${params.lang}`, `news_mpsc_${params.lang}`]
      : [`news_${params.exam.toLowerCase()}_${params.lang}`];

  for (const topic of topics) {
    await fetch(
      `https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`,
      {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${token}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          message: {
            topic,
            notification: { title: 'Shortlist · Must Read', body: params.title },
            data: { news_id: params.newsId },
          },
        }),
      },
    );
  }

  await env.DB.prepare(
    "INSERT OR REPLACE INTO config (key, value, updated_at) VALUES (?, ?, datetime('now'))",
  )
    .bind(capKey, String(currentCount + 1))
    .run();

  return { sent: true };
}
