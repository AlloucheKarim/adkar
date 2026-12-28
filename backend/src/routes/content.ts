import { Env } from '../config/env';
import { fetchQuranFoundation } from '../services/qf_client';

interface RouteMatch {
  qfPath: string;
  allowedParams: string[];
  cacheTtlSeconds: number;
}

const CHAPTER_ID = /^([1-9]|[1-9][0-9]|10[0-9]|11[0-4])$/;
const POSITIVE_INT = /^[1-9][0-9]*$/;
const VERSE_KEY = /^([1-9]|[1-9][0-9]|10[0-9]|11[0-4]):[1-9][0-9]*$/;

/**
 * Strictly whitelisted proxy routes matching Quran Foundation Content API v4.
 * Prevents exposing an open proxy while keeping Flutter decoupled from secrets.
 */
export function matchContentRoute(pathname: string): RouteMatch | null {
  const normalized = pathname.replace(/\/+$/, '') || '/';
  const path = normalized.startsWith('/v1/') ? normalized.slice(3) : normalized;

  if (path === '/chapters') {
    return { qfPath: '/chapters', allowedParams: ['language'], cacheTtlSeconds: 86_400 };
  }

  let m = path.match(/^\/chapters\/([^/]+)$/);
  if (m && CHAPTER_ID.test(m[1])) {
    return { qfPath: `/chapters/${m[1]}`, allowedParams: ['language'], cacheTtlSeconds: 86_400 };
  }

  m = path.match(/^\/chapters\/([^/]+)\/info$/);
  if (m && CHAPTER_ID.test(m[1])) {
    return { qfPath: `/chapters/${m[1]}/info`, allowedParams: ['language'], cacheTtlSeconds: 86_400 };
  }

  m = path.match(/^\/verses\/by_chapter\/([^/]+)$/);
  if (m && CHAPTER_ID.test(m[1])) {
    return {
      qfPath: `/verses/by_chapter/${m[1]}`,
      allowedParams: [
        'language',
        'words',
        'translations',
        'audio',
        'tafsirs',
        'word_fields',
        'translation_fields',
        'fields',
        'page',
        'per_page',
      ],
      cacheTtlSeconds: 3600,
    };
  }

  m = path.match(/^\/verses\/by_key\/([^/]+)$/);
  if (m && VERSE_KEY.test(decodeURIComponent(m[1]))) {
    const key = decodeURIComponent(m[1]);
    return {
      qfPath: `/verses/by_key/${key}`,
      allowedParams: [
        'language',
        'words',
        'translations',
        'audio',
        'tafsirs',
        'word_fields',
        'translation_fields',
        'fields',
      ],
      cacheTtlSeconds: 3600,
    };
  }

  m = path.match(/^\/verses\/by_page\/([^/]+)$/);
  if (m && POSITIVE_INT.test(m[1])) {
    return {
      qfPath: `/verses/by_page/${m[1]}`,
      allowedParams: [
        'language',
        'words',
        'translations',
        'audio',
        'tafsirs',
        'word_fields',
        'translation_fields',
        'fields',
      ],
      cacheTtlSeconds: 3600,
    };
  }

  if (path === '/resources/translations') {
    return { qfPath: '/resources/translations', allowedParams: ['language'], cacheTtlSeconds: 86_400 };
  }
  if (path === '/resources/tafsirs') {
    return { qfPath: '/resources/tafsirs', allowedParams: ['language'], cacheTtlSeconds: 86_400 };
  }
  if (path === '/resources/recitations') {
    return { qfPath: '/resources/recitations', allowedParams: ['language'], cacheTtlSeconds: 86_400 };
  }
  if (path === '/resources/chapter_reciters') {
    return {
      qfPath: '/resources/chapter_reciters',
      allowedParams: ['language'],
      cacheTtlSeconds: 86_400,
    };
  }

  // Content Sync (official offline-first endpoint)
  if (path === '/resources/sync') {
    return {
      qfPath: '/resources/sync',
      allowedParams: ['resources', 'bootstrap', 'sync_token', 'limit', 'page'],
      cacheTtlSeconds: 0,
    };
  }

  m = path.match(/^\/resources\/snapshots\/([^/]+)\/([^/]+)$/);
  if (m && /^[a-z0-9_]+$/i.test(m[1]) && POSITIVE_INT.test(m[2])) {
    return {
      qfPath: `/resources/snapshots/${m[1]}/${m[2]}`,
      allowedParams: [],
      cacheTtlSeconds: 3600,
    };
  }

  m = path.match(/^\/tafsirs\/([^/]+)\/by_ayah\/([^/]+)$/);
  if (m && POSITIVE_INT.test(m[1]) && VERSE_KEY.test(decodeURIComponent(m[2]))) {
    return {
      qfPath: `/tafsirs/${m[1]}/by_ayah/${decodeURIComponent(m[2])}`,
      allowedParams: ['locale'],
      cacheTtlSeconds: 86_400,
    };
  }

  m = path.match(/^\/tafsirs\/([^/]+)\/by_chapter\/([^/]+)$/);
  if (m && POSITIVE_INT.test(m[1]) && CHAPTER_ID.test(m[2])) {
    return {
      qfPath: `/tafsirs/${m[1]}/by_chapter/${m[2]}`,
      allowedParams: ['locale', 'page', 'per_page'],
      cacheTtlSeconds: 86_400,
    };
  }

  m = path.match(/^\/recitations\/([^/]+)\/by_chapter\/([^/]+)$/);
  if (m && POSITIVE_INT.test(m[1]) && CHAPTER_ID.test(m[2])) {
    return {
      qfPath: `/recitations/${m[1]}/by_chapter/${m[2]}`,
      allowedParams: ['page', 'per_page'],
      cacheTtlSeconds: 86_400,
    };
  }

  m = path.match(/^\/chapter_recitations\/([^/]+)$/);
  if (m && POSITIVE_INT.test(m[1])) {
    return {
      qfPath: `/chapter_recitations/${m[1]}`,
      allowedParams: ['language'],
      cacheTtlSeconds: 86_400,
    };
  }

  m = path.match(/^\/chapter_recitations\/([^/]+)\/([^/]+)$/);
  if (m && POSITIVE_INT.test(m[1]) && CHAPTER_ID.test(m[2])) {
    return {
      qfPath: `/chapter_recitations/${m[1]}/${m[2]}`,
      allowedParams: ['segments'],
      cacheTtlSeconds: 86_400,
    };
  }

  return null;
}

export async function handleContentRequest(
  env: Env,
  requestUrl: URL,
  match: RouteMatch,
): Promise<Response> {
  const filteredParams = new URLSearchParams();
  for (const param of match.allowedParams) {
    const val = requestUrl.searchParams.get(param);
    if (val !== null && val.length > 0) {
      filteredParams.set(param, val);
    }
  }

  const upstream = await fetchQuranFoundation(
    env,
    match.qfPath,
    filteredParams,
    match.cacheTtlSeconds,
  );

  const headers = new Headers({
    'Content-Type': upstream.contentType,
    'Cache-Control': upstream.cacheControl,
    'X-Content-Type-Options': 'nosniff',
  });
  if (upstream.retryAfter) {
    headers.set('Retry-After', upstream.retryAfter);
  }

  return new Response(upstream.body, {
    status: upstream.status,
    headers,
  });
}
