import std;
import cache_prefetch from "..";

fn main() {
    var c = cache_prefetch::PrefetchCache { cap: 4, len: 2, .. };
    let r = cache_prefetch::prefetch_keys(c, 10, 12, 3);
    assert(r.ok && r.stride == 2 && r.fetched == 2 && c.len == 4 && c.keys[2] == 14 && c.keys[3] == 16);

    let bad = cache_prefetch::prefetch_keys(c, 12, 10, 2);
    assert(!bad.ok && bad.rc == 1);
    assert(cache_prefetch::prefetch_diagnostic(bad.rc) == "invalid stride, depth, or cache capacity");
    // edge coverage
    let inv = cache_prefetch::prefetch_keys(c, 0, 10, 2);
    assert(!inv.ok && inv.rc == 1);
    print("E2E OK");
}
