namespace linalg_qr_core;

import std;
import math;

fn ortho_error(q: const f64[:], m: i64, n: i64) -> f64 {
    var mx = 0.0;
    for i in 0..n {
        for j in 0..n {
            var dot = 0.0;
            for r in 0..m { dot += q[r * n + i] * q[r * n + j]; }
            let target = if i == j { 1.0 } else { 0.0 };
            let d = abs(dot - target);
            if d > mx { mx = d; }
        }
    }
    return mx;
}
