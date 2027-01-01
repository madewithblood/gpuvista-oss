#!/usr/bin/env python3
"""Tiny stdlib load test for GPUVista public endpoints (p50/p95/p99 + status counts)."""
import argparse
import collections
import statistics
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor


def one(base, path, timeout):
    t0 = time.perf_counter()
    status = 0
    try:
        req = urllib.request.Request(base.rstrip("/") + path, headers={"User-Agent": "GPUVista-LoadTest/1.0"})
        with urllib.request.urlopen(req, timeout=timeout) as r:
            status = r.status
            r.read()
    except urllib.error.HTTPError as e:
        status = e.code
        try:
            e.read()
        except Exception:
            pass
    except Exception:
        status = 0
    return status, (time.perf_counter() - t0) * 1000.0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--base", default="http://127.0.0.1:3141")
    ap.add_argument("--path", action="append", default=[])
    ap.add_argument("--requests", type=int, default=200)
    ap.add_argument("--concurrency", type=int, default=10)
    ap.add_argument("--timeout", type=float, default=10.0)
    args = ap.parse_args()
    paths = args.path or ["/v1/gpu-summaries?limit=50", "/v1/providers?limit=50", "/gpus", "/"]
    jobs = []
    for i in range(args.requests):
        jobs.append(paths[i % len(paths)])
    results = []
    counts = collections.Counter()
    with ThreadPoolExecutor(max_workers=args.concurrency) as ex:
        for status, ms in ex.map(lambda p: one(args.base, p, args.timeout), jobs):
            counts[status] += 1
            results.append(ms)
    results.sort()

    def pct(p):
        if not results:
            return 0.0
        idx = min(len(results) - 1, int(round((p / 100.0) * (len(results) - 1))))
        return results[idx]

    ok = counts.get(200, 0)
    print(f"requests={args.requests} concurrency={args.concurrency} ok={ok} statuses={dict(counts)}")
    print(f"p50_ms={pct(50):.2f} p95_ms={pct(95):.2f} p99_ms={pct(99):.2f} max_ms={max(results) if results else 0:.2f} mean_ms={statistics.mean(results) if results else 0:.2f}")
    return 0 if ok == args.requests and pct(95) < 300.0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
