import std;
import pqc_shake from "..";

fn main() {
    // 01. Official NIST FIPS 202 SHAKE128("") & SHAKE256("") & SHAKE128("abc") & SHAKE256("abc") vectors
    let s128_e = pqc_shake::squeeze_xof(128, "", 16);
    assert(s128_e.ok && s128_e.rate_bytes == 168);
    // 7f 9c 2b a4 e8 8f 82 7d 61 60 45 50 76 05 85 3e
    assert(s128_e.bytes[0] == 0x7f && s128_e.bytes[1] == 0x9c && s128_e.bytes[2] == 0x2b && s128_e.bytes[3] == 0xa4);
    assert(s128_e.bytes[14] == 0x85 && s128_e.bytes[15] == 0x3e);

    let s256_e = pqc_shake::squeeze_xof(256, "", 16);
    assert(s256_e.ok && s256_e.rate_bytes == 136);
    // 46 b9 dd 2b 0b a8 8d 13 23 3b 3f eb 74 3e eb 24
    assert(s256_e.bytes[0] == 0x46 && s256_e.bytes[1] == 0xb9 && s256_e.bytes[2] == 0xdd && s256_e.bytes[15] == 0x24);

    let s128_abc = pqc_shake::squeeze_xof(128, "abc", 16);
    assert(s128_abc.ok && s128_abc.bytes[0] == 0x58 && s128_abc.bytes[1] == 0x81 && s128_abc.bytes[15] == 0xa7);

    let s256_abc = pqc_shake::squeeze_xof(256, "abc", 16);
    assert(s256_abc.ok && s256_abc.bytes[0] == 0x48 && s256_abc.bytes[1] == 0x33 && s256_abc.bytes[15] == 0x4d);

    // 02. Prefix consistency & boundary diagnostics
    let s128_64 = pqc_shake::squeeze_xof(128, "", 64);
    assert(s128_64.ok && s128_64.bytes[0] == s128_e.bytes[0] && s128_64.bytes[15] == s128_e.bytes[15]);
    let bad_b = pqc_shake::squeeze_xof(512, "abc", 16);
    assert(!bad_b.ok && bad_b.rc == 1);
    assert(pqc_shake::shake_diagnostic(bad_b.rc) == "unsupported SHAKE security bits (must be 128 or 256)");
    let bad_l = pqc_shake::squeeze_xof(128, "abc", 0);
    assert(!bad_l.ok && bad_l.rc == 2);

    // 03. Isolated replay deterministic
    let s256_abc_b = pqc_shake::squeeze_xof(256, "abc", 16);
    assert(s256_abc_b.bytes[0] == 0x48 && s256_abc_b.bytes[15] == 0x4d);

    let long_msg: u8[150] = [0x61; 150];
    let s256_long = pqc_shake::squeeze_xof(256, long_msg[..], 16);
    assert(s256_long.ok && s256_long.rate_bytes == 136 && s256_long.out_len == 16);
    assert(pqc_shake::shake_diagnostic(2) == "output length out of supported range 1..64");
    assert(pqc_shake::shake_diagnostic(99) == "unknown shake error");
    print("E2E OK");
}
