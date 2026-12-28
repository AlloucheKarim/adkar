export interface Env {
  QF_ENV?: string;
  QF_CLIENT_ID?: string;
  QF_CLIENT_SECRET?: string;
  QF_SCOPES?: string;
  ALLOWED_ORIGINS?: string;
  RATE_LIMIT_PER_MINUTE?: string;
  APP_PROXY_KEY?: string;
}

export interface QfEndpoints {
  env: 'prelive' | 'production';
  oauthTokenUrl: string;
  apiBaseUrl: string;
}

export function resolveQfEndpoints(rawEnv?: string): QfEndpoints {
  const normalized = (rawEnv ?? 'prelive').trim().toLowerCase();
  if (normalized === 'production' || normalized === 'prod') {
    return {
      env: 'production',
      oauthTokenUrl: 'https://oauth2.quran.foundation/oauth2/token',
      apiBaseUrl: 'https://apis.quran.foundation/content/api/v4',
    };
  }
  return {
    env: 'prelive',
    oauthTokenUrl: 'https://prelive-oauth2.quran.foundation/oauth2/token',
    apiBaseUrl: 'https://apis-prelive.quran.foundation/content/api/v4',
  };
}

export function requireQfCredentials(env: Env): {
  clientId: string;
  clientSecret: string;
  scopes: string;
} {
  const clientId = env.QF_CLIENT_ID?.trim();
  const clientSecret = env.QF_CLIENT_SECRET?.trim();
  if (!clientId || !clientSecret) {
    throw new ProxyConfigError(
      'Missing Quran Foundation server credentials (QF_CLIENT_ID / QF_CLIENT_SECRET).',
    );
  }
  const scopes = (env.QF_SCOPES ?? '').trim();
  return { clientId, clientSecret, scopes };
}

export function parseRateLimit(raw?: string): number {
  const parsed = Number.parseInt(raw ?? '120', 10);
  if (Number.isNaN(parsed) || parsed < 1) {
    return 120;
  }
  return Math.min(parsed, 1000);
}

export class ProxyConfigError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'ProxyConfigError';
  }
}
