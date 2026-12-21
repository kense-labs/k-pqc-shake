namespace pqc_shake;

import std;
import .internal.pqc_shake_core;

struct XofResult {
    ok:         bool   = false,
    rc:         i64    = 0,
    rate_bytes: i64    = 0,
    out_len:    i64    = 0,
    bytes:      u8[64] = [0; 64],
}

fn shake_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unsupported SHAKE security bits (must be 128 or 256)"; }
    if rc == 2 { return "output length out of supported range 1..64"; }
    return "unknown shake error";
}

inline fn squeeze_xof(bits: i64, data: const u8[:], out_len: i64) -> XofResult {
    if bits != 128 && bits != 256 {
        return XofResult { ok: false, rc: 1, .. };
    }
    if out_len <= 0 || out_len > 64 {
        return XofResult { ok: false, rc: 2, .. };
    }
    let rate = if bits == 128 { 168 } else { 136 };
    let buf = pqc_shake_core::shake_absorb_squeeze(rate, data, out_len);
    return XofResult { ok: true, rc: 0, rate_bytes: rate, out_len: out_len, bytes: buf };
}
