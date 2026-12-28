import { Env, requireQfCredentials, resolveQfEndpoints } from '../config/env';

interface CachedToken {
  accessToken: string;
  expiresAtMs: number;
  cacheKey: string;
}

// Never log token values or secrets.
let tokenCache: CachedToken | null = null;
const EXPIRY_SAFETY_BUFFER_MS = 60_000;

export class OAuthError extends Error {
  readonly status: number;
  constructor(message: string, status: number) {
    super(message);
    this.name = 'OAuthError';
    this.status = status;
  }
}

export function clearCachedToken(): void {
  tokenCache = null;
}

export async function getAccessToken(env: Env, forceRefresh = false): Promise<{
  accessToken: string;
  clientId: string;
}> {
  const { clientId, clientSecret, scopes } = requireQfCredentials(env);
  const endpoints = resolveQfEndpoints(env.QF_ENV);
  const cacheKey = `${endpoints.env}:${clientId}:${scopes}`;
  const now = Date.now();

  if (
    !forceRefresh &&
    tokenCache &&
    tokenCache.cacheKey === cacheKey &&
    now < tokenCache.expiresAtMs - EXPIRY_SAFETY_BUFFER_MS
  ) {
    return { accessToken: tokenCache.accessToken, clientId };
  }

  const basicCredentials = btoa(`${clientId}:${clientSecret}`);
  const body = new URLSearchParams({
    grant_type: 'client_credentials',
  });
  if (scopes.length > 0) {
    body.set('scope', scopes);
  }

  const response = await fetch(endpoints.oauthTokenUrl, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/x-www-form-urlencoded',
      Accept: 'application/json',
      Authorization: `Basic ${basicCredentials}`,
    },
    body: body.toString(),
  });

  if (!response.ok) {
    // Do NOT include upstream body verbatim if it could echo credentials; report status only.
    throw new OAuthError(
      `Quran Foundation OAuth2 token request failed with HTTP ${response.status}.`,
      response.status >= 400 && response.status < 600 ? response.status : 502,
    );
  }

  const data = (await response.json()) as {
    access_token?: string;
    expires_in?: number;
  };

  if (!data.access_token || typeof data.access_token !== 'string') {
    throw new OAuthError('OAuth2 token response missing access_token.', 502);
  }

  const expiresInSec =
    typeof data.expires_in === 'number' && data.expires_in > 0
      ? data.expires_in
      : 3600;

  tokenCache = {
    accessToken: data.access_token,
    expiresAtMs: now + expiresInSec * 1000,
    cacheKey,
  };

  return { accessToken: tokenCache.accessToken, clientId };
}
