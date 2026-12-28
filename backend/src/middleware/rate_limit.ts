interface Bucket {
  count: number;
  resetAt: number;
}

const WINDOW_MS = 60_000;
const buckets = new Map<string, Bucket>();

export interface RateLimitResult {
  allowed: boolean;
  limit: number;
  remaining: number;
  retryAfterSeconds: number;
}

/**
 * Simple in-memory fixed-window limiter scoped per Worker isolate.
 * For strict global rate limiting across all PoPs, configure Cloudflare WAF Rate Limiting rules.
 */
export function checkRateLimit(clientKey: string, limitPerMinute: number): RateLimitResult {
  const now = Date.now();
  // Periodic pruning to avoid unbounded memory growth.
  if (buckets.size > 5000) {
    for (const [key, entry] of buckets.entries()) {
      if (entry.resetAt <= now) {
        buckets.delete(key);
      }
    }
  }

  const existing = buckets.get(clientKey);
  if (!existing || existing.resetAt <= now) {
    buckets.set(clientKey, { count: 1, resetAt: now + WINDOW_MS });
    return {
      allowed: true,
      limit: limitPerMinute,
      remaining: Math.max(0, limitPerMinute - 1),
      retryAfterSeconds: 0,
    };
  }

  if (existing.count >= limitPerMinute) {
    return {
      allowed: false,
      limit: limitPerMinute,
      remaining: 0,
      retryAfterSeconds: Math.max(1, Math.ceil((existing.resetAt - now) / 1000)),
    };
  }

  existing.count += 1;
  return {
    allowed: true,
    limit: limitPerMinute,
    remaining: Math.max(0, limitPerMinute - existing.count),
    retryAfterSeconds: 0,
  };
}
