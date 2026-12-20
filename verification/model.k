import std;
import math;
import linalg_qr from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let ms = [1, 2, 3, 6];
    for mi in 0..4 {
        let m = ms[mi];
        for n in 1..4 {
            for rank_ok in 0..2 {
                var a: f64[>..] = [];
                for r in 0..m {
                    for c in 0..n {
                        if rank_ok == 0 {
                            a.push(0.0);
                        } else if r == c {
                            a.push(2.0);
                        } else if r == m - 1 && c == 0 {
                            a.push(1.0);
                        } else {
                            a.push(0.0);
                        }
                    }
                }
                let res = linalg_qr::decompose_qr(a[..], m, n);
                let exp = n <= m && rank_ok == 1;
                let post = if exp {
                    res.rc == 0 && res.ortho_err < 1.0e-10 && res.r[0] > 0.0
                } else {
                    res.rc > 0
                };
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
