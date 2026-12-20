import std;
import cache_prefetch from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for stride in 0..3 {
        for depth in 0..4 {
            for used in 0..4 {
                var c = cache_prefetch::PrefetchCache { cap: 3, len: used, .. };
                let exp = stride > 0 && depth > 0;
                let room = 3 - used;
                let wf = if exp { if depth < room { depth } else { room } } else { 0 };
                let r = cache_prefetch::prefetch_keys(c, 5, 5 + stride, depth);
                let post = if exp {
                    r.rc == 0 && r.stride == stride && r.fetched == wf && c.len == (used + wf) && c.len <= 3
                } else {
                    r.rc > 0 && c.len == used
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
