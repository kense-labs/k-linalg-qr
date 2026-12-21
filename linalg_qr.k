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

inline fn qr_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid dimensions (require 1<=n<=m<=6)"; }
    if rc == 2 { return "input buffer length mismatch"; }
    return "rank-deficient matrix";
}

inline fn decompose_qr(a: const f64[:], m: i64, n: i64) -> QrFactor {
    if m < 1 || n < 1 || m > 6 || n > m {
        return QrFactor { ok: false, rc: 1, .. };
    }
    if a.len != m * n {
        return QrFactor { ok: false, rc: 2, .. };
    }
    var v:  f64[64] = [0.0; 64];
    var qm: f64[64] = [0.0; 64];
    var rm: f64[64] = [0.0; 64];
    for i in 0..a.len { v[i & 63] = a[i]; }

    for k in 0..n {
        var norm2 = 0.0;
        for r in 0..m { let vrk = v[(r * n + k) & 63]; norm2 += vrk * vrk; }
        let norm = sqrt(norm2);
        if norm < 1.0e-12 {
            return QrFactor { ok: false, rc: 3, .. };
        }
        rm[(k * n + k) & 63] = norm;
        for r in 0..m { qm[(r * n + k) & 63] = v[(r * n + k) & 63] / norm; }
        for j in (k + 1)..n {
            var dot = 0.0;
            for r in 0..m { let rn = r * n; dot += qm[(rn + k) & 63] * v[(rn + j) & 63]; }
            rm[(k * n + j) & 63] = dot;
            for r in 0..m { let rn = r * n; v[(rn + j) & 63] -= dot * qm[(rn + k) & 63]; }
        }
    }
    var out = QrFactor { ok: true, rc: 0, rows: m, cols: n, ortho_err: linalg_qr_core::ortho_error(qm, m, n), .. };
    let mn = m * n;
    let nn = n * n;
    for idx in 0..out.q.len {
        if idx < mn { out.q[idx] = qm[idx]; }
        if idx < nn { out.r[idx] = rm[idx]; }
    }
    return out;
}
