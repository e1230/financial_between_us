/**
 * Group invitation links, `GET /g/LIQ-7K4P`, and the Digital Asset Links
 * file that lets Android open them in the app (`GET
 * /.well-known/assetlinks.json`).
 *
 * With the app installed and the links verified, Android opens the app
 * directly and this page is never seen. Otherwise (no app, or a browser that
 * does not hand the link over), it shows the code and a button that opens
 * the app with an explicit intent. It never reads Firestore.
 */

export interface LinksEnv {
  /** Android application id. */
  ANDROID_PACKAGE: string;
  /** SHA-256 fingerprints of the signing certificates, comma separated. */
  ANDROID_CERT_SHA256: string;
  /** Optional page where friends can download the APK. */
  APK_DOWNLOAD_URL?: string;
}

/** Same pattern as `GroupCode.pattern` in the app. */
export const GROUP_CODE = /^[A-Z]{3}-[A-HJ-NP-Z2-9]{4}$/;

export const ASSET_LINKS_PATH = '/.well-known/assetlinks.json';
const INVITE_PREFIX = '/g/';

/** The join code of an invitation path (`/g/liq7k4p` → `LIQ-7K4P`), or `null`. */
export function inviteCodeOf(pathname: string): string | null {
  if (!pathname.startsWith(INVITE_PREFIX)) return null;
  let raw: string;
  try {
    raw = decodeURIComponent(pathname.slice(INVITE_PREFIX.length));
  } catch {
    return null;
  }
  raw = raw.replace(/\/$/, '').toUpperCase().replace(/[\s-]/g, '');
  const code = raw.length > 3 ? `${raw.slice(0, 3)}-${raw.slice(3)}` : raw;
  return GROUP_CODE.test(code) ? code : null;
}

/** Contents of `assetlinks.json`. */
export function assetLinks(env: LinksEnv): unknown[] {
  const fingerprints = env.ANDROID_CERT_SHA256.split(',')
    .map((f) => f.trim().toUpperCase())
    .filter((f) => f.length > 0);
  return [
    {
      relation: ['delegate_permission/common.handle_all_urls'],
      target: {
        namespace: 'android_app',
        package_name: env.ANDROID_PACKAGE,
        sha256_cert_fingerprints: fingerprints,
      },
    },
  ];
}

const escapeHtml = (value: string) =>
  value.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);

/** The fallback page of the invitation to [code], served from [host]. */
export function invitePage(code: string, host: string, env: LinksEnv): string {
  const intent =
    `intent://${host}${INVITE_PREFIX}${code}` +
    `#Intent;scheme=https;package=${env.ANDROID_PACKAGE};end`;
  const download = env.APK_DOWNLOAD_URL?.startsWith('https://')
    ? `<a class="secondary" href="${escapeHtml(env.APK_DOWNLOAD_URL)}">Descargar la app</a>`
    : '';
  return `<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">
<title>Invitación a un grupo</title>
<style>
  :root { color-scheme: dark; }
  * { box-sizing: border-box; }
  body {
    margin: 0; min-height: 100vh; display: grid; place-items: center;
    padding: 16px; background: #111111; color: #F2F2F2;
    font: 16px/1.5 system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
  }
  main {
    width: 100%; max-width: 400px; padding: 24px; border-radius: 24px;
    background: #1A1A1A; border: 1px solid #2E2E2E;
  }
  h1 { margin: 0 0 8px; font-size: 22px; line-height: 28px; }
  p { margin: 0 0 24px; color: rgba(242, 242, 242, 0.6); font-size: 14px; }
  .code {
    margin-bottom: 24px; padding: 16px; border-radius: 12px; background: #242424;
    font-size: 28px; font-weight: 600; letter-spacing: 2px; text-align: center;
    font-variant-numeric: tabular-nums; user-select: all;
  }
  a {
    display: block; padding: 14px 24px; border-radius: 999px; text-align: center;
    text-decoration: none; font-weight: 600;
  }
  .primary { background: #28DE4B; color: #111111; }
  .secondary { margin-top: 8px; color: #F2F2F2; border: 1px solid #2E2E2E; }
</style>
</head>
<body>
<main>
  <h1>Te invitaron a un grupo</h1>
  <p>Abre esta invitación en tu teléfono Android con Financial Between Us instalada. Si no se abre, únete desde la app con este código.</p>
  <div class="code">${escapeHtml(code)}</div>
  <a class="primary" href="${escapeHtml(intent)}">Abrir en Financial Between Us</a>
  ${download}
</main>
</body>
</html>`;
}

/** Response of a links route, or `null` when [request] is not one. */
export function handleLinks(request: Request, env: LinksEnv): Response | null {
  const url = new URL(request.url);
  const isAssetLinks = url.pathname === ASSET_LINKS_PATH;
  const isInvite = url.pathname.startsWith(INVITE_PREFIX);
  if (!isAssetLinks && !isInvite) return null;
  if (request.method !== 'GET' && request.method !== 'HEAD') {
    return new Response('method not allowed', { status: 405 });
  }
  if (isAssetLinks) {
    return new Response(JSON.stringify(assetLinks(env)), {
      headers: {
        'content-type': 'application/json',
        'cache-control': 'public, max-age=3600',
      },
    });
  }
  const code = inviteCodeOf(url.pathname);
  if (code === null) return new Response('not found', { status: 404 });
  return new Response(invitePage(code, url.host, env), {
    headers: {
      'content-type': 'text/html; charset=utf-8',
      'cache-control': 'no-store',
      'x-content-type-options': 'nosniff',
      'referrer-policy': 'no-referrer',
      'content-security-policy':
        "default-src 'none'; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'",
    },
  });
}
