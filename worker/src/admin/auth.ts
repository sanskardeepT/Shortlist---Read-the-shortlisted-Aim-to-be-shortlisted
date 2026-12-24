const COOKIE_NAME = 'shortlist_admin';

async function signToken(secret: string, payload: string): Promise<string> {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey(
    'raw',
    enc.encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const sig = await crypto.subtle.sign('HMAC', key, enc.encode(payload));
  const hex = Array.from(new Uint8Array(sig))
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
  return `${payload}.${hex}`;
}

export async function createAdminCookie(secret: string): Promise<string> {
  const exp = Date.now() + 7 * 24 * 60 * 60 * 1000;
  const token = await signToken(secret, `admin:${exp}`);
  return `${COOKIE_NAME}=${token}; Path=/admin; HttpOnly; SameSite=Lax; Max-Age=604800`;
}

export async function isAdminAuthenticated(
  request: Request,
  secret: string,
): Promise<boolean> {
  if (!secret) return false;
  const cookieHeader = request.headers.get('Cookie') ?? '';
  const match = cookieHeader.match(new RegExp(`${COOKIE_NAME}=([^;]+)`));
  if (!match) return false;

  const value = match[1];
  const dotIdx = value.lastIndexOf('.');
  if (dotIdx <= 0) return false;

  const payload = value.slice(0, dotIdx);
  const expected = await signToken(secret, payload);
  if (value !== expected) return false;

  const parts = payload.split(':');
  const exp = Number(parts[1]);
  return Number.isFinite(exp) && Date.now() < exp;
}

export function clearAdminCookie(): string {
  return `${COOKIE_NAME}=; Path=/admin; HttpOnly; SameSite=Lax; Max-Age=0`;
}
