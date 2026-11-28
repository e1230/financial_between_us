import { describe, expect, it } from 'vitest';

import { assetLinks, handleLinks, inviteCodeOf, invitePage, type LinksEnv } from '../src/links';

const env: LinksEnv = {
  ANDROID_PACKAGE: 'com.example.fbu',
  ANDROID_CERT_SHA256: 'aa:bb , CC:DD,',
};

const get = (path: string, method = 'GET') =>
  handleLinks(new Request(`https://fbu.example.dev${path}`, { method }), env);

describe('invitation links', () => {
  it('reads and normalizes the code', () => {
    expect(inviteCodeOf('/g/LIQ-7K4P')).toBe('LIQ-7K4P');
    expect(inviteCodeOf('/g/liq7k4p/')).toBe('LIQ-7K4P');
    expect(inviteCodeOf('/g/LIQ-0000')).toBeNull();
    expect(inviteCodeOf('/g/%E0%A4%A')).toBeNull();
    expect(inviteCodeOf('/x/LIQ-7K4P')).toBeNull();
  });

  it('lists the package and every fingerprint in assetlinks.json', async () => {
    expect(assetLinks(env)).toEqual([
      {
        relation: ['delegate_permission/common.handle_all_urls'],
        target: {
          namespace: 'android_app',
          package_name: 'com.example.fbu',
          sha256_cert_fingerprints: ['AA:BB', 'CC:DD'],
        },
      },
    ]);
    const response = get('/.well-known/assetlinks.json');
    expect(response?.headers.get('content-type')).toBe('application/json');
    expect(await response?.json()).toEqual(assetLinks(env));
  });

  it('serves the invitation page with an intent to the app', async () => {
    const response = get('/g/liq-7k4p');
    expect(response?.status).toBe(200);
    const html = await response!.text();
    expect(html).toContain('LIQ-7K4P');
    expect(html).toContain(
      'intent://fbu.example.dev/g/LIQ-7K4P#Intent;scheme=https;package=com.example.fbu;end',
    );
    expect(html).not.toContain('Descargar la app');
  });

  it('shows the download button only for an https URL, escaped', () => {
    const page = (url: string) =>
      invitePage('LIQ-7K4P', 'fbu.example.dev', { ...env, APK_DOWNLOAD_URL: url });
    expect(page('https://example.com/a?b="c"&d')).toContain(
      'href="https://example.com/a?b=&#34;c&#34;&#38;d"',
    );
    expect(page('javascript:alert(1)')).not.toContain('Descargar la app');
  });

  it('rejects malformed codes and other methods, and ignores other paths', () => {
    expect(get('/g/<script>')?.status).toBe(404);
    expect(get('/g/LIQ-7K4P', 'POST')?.status).toBe(405);
    expect(get('/v1/notify', 'POST')).toBeNull();
  });
});
