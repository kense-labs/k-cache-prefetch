namespace cache_prefetch;

import std;
import .internal.cache_prefetch_core;

struct PrefetchCache {
    cap:  i64     = 8,
    len:  i64     = 0,
    keys: i64[16] = [0; 16],
}

struct PrefetchReport {
    ok:      bool = false,
    rc:      i64  = 0,
    stride:  i64  = 0,
    fetched: i64  = 0,
}

inline fn prefetch_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "invalid stride, depth, or cache capacity";
}

inline fn prefetch_keys(c: PrefetchCache&, prev_key: i64, cur_key: i64, depth: i64) -> PrefetchReport {
    if prev_key <= 0 || cur_key <= 0 || depth <= 0 || c.cap <= 0 || c.cap > 16 {
        return PrefetchReport { ok: false, rc: 1, stride: 0, fetched: 0 };
    }
    let stride = cache_prefetch_core::detect_stride(prev_key, cur_key);
    if stride <= 0 {
        return PrefetchReport { ok: false, rc: 1, stride: stride, fetched: 0 };
    }
    let room = if c.cap > c.len { c.cap - c.len } else { 0 };
    let to_fetch = if depth < room { depth } else { room };
    for i in 0..to_fetch {
        c.keys[(c.len) & 15] = cur_key + stride * (i + 1);
        c.len += 1;
    }
    return PrefetchReport { ok: true, rc: 0, stride: stride, fetched: to_fetch };
}
