namespace linalg_qr;

import std;
import math;
import .internal.linalg_qr_core;

struct QrFactor {
    ok:        bool    = false,
    rc:        i64     = 0,
    rows:      i64     = 0,
    cols:      i64     = 0,
    q:         f64[36] = [0.0; 36],
    r:         f64[36] = [0.0; 36],
    ortho_err: f64     = 0.0,
}

fn qr_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid dimensions (require 1<=n<=m<=6)"; }
    if rc == 2 { return "input buffer length mismatch"; }
    return "rank-deficient matrix";
}

fn decompose_qr(a: const f64[:], m: i64, n: i64) -> QrFactor {
    if m < 1 || n < 1 || m > 6 || n > m {
        return QrFactor { ok: false, rc: 1, .. };
    }
    if a.len != m * n {
        return QrFactor { ok: false, rc: 2, .. };
    }
    var out = QrFactor { ok: true, rc: 0, rows: m, cols: n, .. };
    var v: f64[36] = [0.0; 36];
    for i in 0..(m * n) { v[i] = a[i]; }

    for k in 0..n {
        var norm2 = 0.0;
        for r in 0..m { norm2 += v[r * n + k] * v[r * n + k]; }
        let norm = sqrt(norm2);
        if norm < 1.0e-12 {
            return QrFactor { ok: false, rc: 3, .. };
        }
        out.r[k * n + k] = norm;
        for r in 0..m { out.q[r * n + k] = v[r * n + k] / norm; }
        for j in (k + 1)..n {
            var dot = 0.0;
            for r in 0..m { dot += out.q[r * n + k] * v[r * n + j]; }
            out.r[k * n + j] = dot;
            for r in 0..m { v[r * n + j] -= dot * out.q[r * n + k]; }
        }
    }
    out.ortho_err = linalg_qr_core::ortho_error(out.q[..], m, n);
    return out;
}
