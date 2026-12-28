import { Env, resolveQfEndpoints } from '../config/env';
import { clearCachedToken, getAccessToken } from './oauth';

export interface QfProxyResponse {
  status: number;
  body: string;
  contentType: string;
  cacheControl: string;
  retryAfter?: string;
}

/**
 * Proxies a validated Content API v4 GET path to Quran Foundation.
 * Automatically adds `x-auth-token` and `x-client-id` headers,
 * refreshes the OAuth2 token once on HTTP 401, and passes through
 * meaningful 403 / 429 / 5xx statuses without exposing secrets.
 */
export async function fetchQuranFoundation(
  env: Env,
  relativePath: string,
  searchParams: URLSearchParams,
  cacheTtlSeconds = 300,
): Promise<QfProxyResponse> {
  const endpoints = resolveQfEndpoints(env.QF_ENV);
  const cleanPath = relativePath.startsWith('/') ? relativePath : `/${relativePath}`;
  const url = new URL(`${endpoints.apiBaseUrl}${cleanPath}`);
  searchParams.forEach((value, key) => {
    url.searchParams.append(key, value);
  });

  const execute = async (forceRefresh: boolean): Promise<Response> => {
    const { accessToken, clientId } = await getAccessToken(env, forceRefresh);
    return fetch(url.toString(), {
      method: 'GET',
      headers: {
        Accept: 'application/json',
        'x-auth-token': accessToken,
        'x-client-id': clientId,
      },
    });
  };

  let upstream = await execute(false);

  // Refresh token once if rejected as expired/invalid.
  if (upstream.status === 401) {
    clearCachedToken();
    upstream = await execute(true);
  }

  const retryAfter = upstream.headers.get('Retry-After') ?? undefined;
  const contentType = upstream.headers.get('Content-Type') ?? 'application/json; charset=utf-8';
  const body = await upstream.text();

  if (upstream.status === 429) {
    return {
      status: 429,
      body: JSON.stringify({
        error: 'rate_limited',
        message: 'Quran Foundation API rate limit exceeded. Please retry later.',
        retry_after: retryAfter ?? null,
      }),
      contentType: 'application/json; charset=utf-8',
      cacheControl: 'no-store',
      retryAfter,
    };
  }

  if (upstream.status === 401 || upstream.status === 403) {
    return {
      status: upstream.status,
      body: JSON.stringify({
        error: upstream.status === 401 ? 'upstream_unauthorized' : 'upstream_forbidden',
        message:
          upstream.status === 403
            ? 'Access denied by Quran Foundation. Verify environment (prelive vs production) and granted scopes.'
            : 'Authentication with Quran Foundation failed.',
      }),
      contentType: 'application/json; charset=utf-8',
      cacheControl: 'no-store',
    };
  }

  if (upstream.status >= 500) {
    return {
      status: 502,
      body: JSON.stringify({
        error: 'upstream_server_error',
        upstream_status: upstream.status,
        message: 'Quran Foundation API is temporarily unavailable.',
      }),
      contentType: 'application/json; charset=utf-8',
      cacheControl: 'no-store',
    };
  }

  return {
    status: upstream.status,
    body,
    contentType,
    cacheControl:
      upstream.status === 200 && cacheTtlSeconds > 0
        ? `public, max-age=${cacheTtlSeconds}`
        : 'no-store',
    retryAfter,
  };
}
