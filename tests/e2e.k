import std;
import math;
import linalg_qr from "..";

fn main() {
    let a = [1.0, 1.0, 0.0, 1.0, 1.0, 0.0];
    let f = linalg_qr::decompose_qr(a[..], 3, 2);
    assert(f.ok && f.rc == 0 && f.ortho_err < 1.0e-11);
    var err = 0.0;
    for i in 0..3 {
        for j in 0..2 {
            let qr = f.q[i * 2 + 0] * f.r[0 * 2 + j] + f.q[i * 2 + 1] * f.r[1 * 2 + j];
            let d = abs(qr - a[i * 2 + j]);
            if d > err { err = d; }
        }
    }
    assert(err < 1.0e-11);

    let dep = [1.0, 2.0, 2.0, 4.0];
    let bad = linalg_qr::decompose_qr(dep[..], 2, 2);
    assert(!bad.ok && bad.rc == 3);
    assert(linalg_qr::qr_diagnostic(bad.rc) == "rank-deficient matrix");

    let id = [1.0, 0.0, 0.0, 1.0];
    let f2 = linalg_qr::decompose_qr(id[..], 2, 2);
    assert(f2.ok && f2.ortho_err < 1.0e-12);

    let bad_dim = linalg_qr::decompose_qr(a[..], 2, 3);
    assert(!bad_dim.ok && bad_dim.rc == 1);
    assert(linalg_qr::qr_diagnostic(0) == "ok");
    assert(linalg_qr::qr_diagnostic(1) == "invalid dimensions (require 1<=n<=m<=6)");
    let bad_len = linalg_qr::decompose_qr(a[..], 2, 2);
    assert(!bad_len.ok && bad_len.rc == 2);
    assert(linalg_qr::qr_diagnostic(2) == "input buffer length mismatch");
    print("E2E OK");
}
