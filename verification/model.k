import std;
import pqc_shake from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let bits_arr: i64[4] = [64, 128, 256, 512];
    let lens:     i64[6] = [0, 1, 16, 32, 64, 65];
    var idx: i64 = 0;
    for bi in 0..4 {
        let bits = bits_arr[bi];
        let valid_b = bits == 128 || bits == 256;
        for mi in 0..3 {
            let msg = if mi == 0 { "" } else if mi == 1 { "abc" } else { "pqc" };
            for li in 0..6 {
                let olen = lens[li];
                let res = pqc_shake::squeeze_xof(bits, msg, olen);
                let exp = valid_b && olen >= 1 && olen <= 64;
                var post = true;
                if exp {
                    let want_rate = if bits == 128 { 168 } else { 136 };
                    post = res.rc == 0 && res.rate_bytes == want_rate && res.out_len == olen;
                    if mi == 0 && bits == 128 { post = post && res.bytes[0] == 0x7f; }
                    if mi == 0 && bits == 256 { post = post && res.bytes[0] == 0x46; }
                    if mi == 1 && bits == 128 { post = post && res.bytes[0] == 0x58; }
                    if mi == 1 && bits == 256 { post = post && res.bytes[0] == 0x48; }
                } else if !valid_b {
                    post = res.rc == 1;
                } else {
                    post = res.rc == 2;
                }
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
