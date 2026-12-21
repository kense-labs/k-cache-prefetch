namespace cache_prefetch_core;

import std;

inline fn detect_stride(k1: i64, k2: i64) -> i64 {
    return k2 - k1;
}
