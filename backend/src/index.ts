import { Env, ProxyConfigError, parseRateLimit, resolveQfEndpoints } from './config/env';
import { checkRateLimit } from './middleware/rate_limit';
import { handleContentRequest, matchContentRoute } from './routes/content';
import { OAuthError } from './services/oauth';

function buildCorsHeaders(request: Request, env: Env): Headers {
  const headers = new Headers();
  const origin = request.headers.get('Origin');
  const allowedRaw = (env.ALLOWED_ORIGINS ?? '').trim();
  if (!origin || !allowedRaw) {
    return headers;
  }
  const allowed = allowedRaw
    .split(',')
    .map((o) => o.trim())
    .filter(Boolean);
  if (allowed.includes(origin) || allowed.includes('*')) {
    headers.set('Access-Control-Allow-Origin', allowed.includes('*') ? '*' : origin);
    headers.set('Access-Control-Allow-Methods', 'GET, OPTIONS');
    headers.set('Access-Control-Allow-Headers', 'Content-Type, X-App-Key');
    headers.set('Vary', 'Origin');
  }
  return headers;
}

function jsonError(status: number, error: string, message: string, extra?: Headers): Response {
  const headers = new Headers(extra);
  headers.set('Content-Type', 'application/json; charset=utf-8');
  headers.set('Cache-Control', 'no-store');
  headers.set('X-Content-Type-Options', 'nosniff');
  return new Response(JSON.stringify({ error, message }), { status, headers });
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const cors = buildCorsHeaders(request, env);

    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: cors });
    }

    const url = new URL(request.url);

    // Health endpoint (never exposes secrets or tokens)
    if (url.pathname === '/health' && request.method === 'GET') {
      const endpoints = resolveQfEndpoints(env.QF_ENV);
      const configured = Boolean(env.QF_CLIENT_ID?.trim() && env.QF_CLIENT_SECRET?.trim());
      const headers = new Headers(cors);
      headers.set('Content-Type', 'application/json; charset=utf-8');
      return new Response(
        JSON.stringify({
          status: 'ok',
          service: 'adhkar-elmuslima-quran-proxy',
          environment: endpoints.env,
          credentials_configured: configured,
        }),
        { status: 200, headers },
      );
    }

    if (request.method !== 'GET') {
      return jsonError(405, 'method_not_allowed', 'Only GET requests are allowed.', cors);
    }

    // Optional lightweight app key check if configured
    const expectedKey = env.APP_PROXY_KEY?.trim();
    if (expectedKey) {
      const providedKey = request.headers.get('X-App-Key')?.trim();
      if (providedKey !== expectedKey) {
        return jsonError(401, 'unauthorized', 'Invalid or missing X-App-Key.', cors);
      }
    }

    // Rate limiting
    const clientIp =
      request.headers.get('CF-Connecting-IP') ??
      request.headers.get('X-Forwarded-For')?.split(',')[0]?.trim() ??
      'unknown';
    const rateResult = checkRateLimit(clientIp, parseRateLimit(env.RATE_LIMIT_PER_MINUTE));
    if (!rateResult.allowed) {
      const headers = new Headers(cors);
      headers.set('Retry-After', String(rateResult.retryAfterSeconds));
      headers.set('X-RateLimit-Limit', String(rateResult.limit));
      headers.set('X-RateLimit-Remaining', '0');
      return jsonError(
        429,
        'rate_limited',
        'Too many requests. Please wait before retrying.',
        headers,
      );
    }

    const match = matchContentRoute(url.pathname);
    if (!match) {
      return jsonError(404, 'not_found', 'Endpoint not available on this proxy.', cors);
    }

    try {
      const response = await handleContentRequest(env, url, match);
      const mergedHeaders = new Headers(response.headers);
      cors.forEach((value, key) => mergedHeaders.set(key, value));
      mergedHeaders.set('X-RateLimit-Limit', String(rateResult.limit));
      mergedHeaders.set('X-RateLimit-Remaining', String(rateResult.remaining));
      return new Response(response.body, {
        status: response.status,
        headers: mergedHeaders,
      });
    } catch (error) {
      if (error instanceof ProxyConfigError) {
        return jsonError(503, 'proxy_not_configured', error.message, cors);
      }
      if (error instanceof OAuthError) {
        return jsonError(error.status, 'oauth_error', error.message, cors);
      }
      return jsonError(502, 'proxy_error', 'Unable to reach Quran Foundation API.', cors);
    }
  },
};
