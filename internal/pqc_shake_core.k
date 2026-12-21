namespace pqc_shake_core;

import std;

let RC: u64[24] = [
    0x0000000000000001, 0x0000000000008082, 0x800000000000808a, 0x8000000080008000,
    0x000000000000808b, 0x0000000080000001, 0x8000000080008081, 0x8000000000008009,
    0x000000000000008a, 0x0000000000000088, 0x0000000080008009, 0x000000008000000a,
    0x000000008000808b, 0x800000000000008b, 0x8000000000008089, 0x8000000000008003,
    0x8000000000008002, 0x8000000000000080, 0x000000000000800a, 0x800000008000000a,
    0x8000000080008081, 0x8000000000008080, 0x0000000080000001, 0x8000000080008008,
];

inline fn keccak_f1600(st: u64[32]&) {
    var a0 = st[0];   var a1 = st[1];   var a2 = st[2];   var a3 = st[3];   var a4 = st[4];
    var a5 = st[5];   var a6 = st[6];   var a7 = st[7];   var a8 = st[8];   var a9 = st[9];
    var a10 = st[10]; var a11 = st[11]; var a12 = st[12]; var a13 = st[13]; var a14 = st[14];
    var a15 = st[15]; var a16 = st[16]; var a17 = st[17]; var a18 = st[18]; var a19 = st[19];
    var a20 = st[20]; var a21 = st[21]; var a22 = st[22]; var a23 = st[23]; var a24 = st[24];

    for round in 0..24 {
        // Theta
        let c0 = a0 ^ a5 ^ a10 ^ a15 ^ a20;
        let c1 = a1 ^ a6 ^ a11 ^ a16 ^ a21;
        let c2 = a2 ^ a7 ^ a12 ^ a17 ^ a22;
        let c3 = a3 ^ a8 ^ a13 ^ a18 ^ a23;
        let c4 = a4 ^ a9 ^ a14 ^ a19 ^ a24;

        let d0 = c4 ^ rotl(c1, 1);
        let d1 = c0 ^ rotl(c2, 1);
        let d2 = c1 ^ rotl(c3, 1);
        let d3 = c2 ^ rotl(c4, 1);
        let d4 = c3 ^ rotl(c0, 1);

        // Rho & Pi directly into registers (0 arrays, 0 modulo, 0 BCE)
        let b0 = a0 ^ d0;
        let b10 = rotl(a1 ^ d1, 1);
        let b20 = rotl(a2 ^ d2, 62);
        let b5 = rotl(a3 ^ d3, 28);
        let b15 = rotl(a4 ^ d4, 27);

        let b16 = rotl(a5 ^ d0, 36);
        let b1 = rotl(a6 ^ d1, 44);
        let b11 = rotl(a7 ^ d2, 6);
        let b21 = rotl(a8 ^ d3, 55);
        let b6 = rotl(a9 ^ d4, 20);

        let b7 = rotl(a10 ^ d0, 3);
        let b17 = rotl(a11 ^ d1, 10);
        let b2 = rotl(a12 ^ d2, 43);
        let b12 = rotl(a13 ^ d3, 25);
        let b22 = rotl(a14 ^ d4, 39);

        let b23 = rotl(a15 ^ d0, 41);
        let b8 = rotl(a16 ^ d1, 45);
        let b18 = rotl(a17 ^ d2, 15);
        let b3 = rotl(a18 ^ d3, 21);
        let b13 = rotl(a19 ^ d4, 8);

        let b14 = rotl(a20 ^ d0, 18);
        let b24 = rotl(a21 ^ d1, 2);
        let b9 = rotl(a22 ^ d2, 61);
        let b19 = rotl(a23 ^ d3, 56);
        let b4 = rotl(a24 ^ d4, 14);

        // Chi + Iota
        a0 = b0 ^ ((~b1) & b2) ^ RC[round];
        a1 = b1 ^ ((~b2) & b3);
        a2 = b2 ^ ((~b3) & b4);
        a3 = b3 ^ ((~b4) & b0);
        a4 = b4 ^ ((~b0) & b1);

        a5 = b5 ^ ((~b6) & b7);
        a6 = b6 ^ ((~b7) & b8);
        a7 = b7 ^ ((~b8) & b9);
        a8 = b8 ^ ((~b9) & b5);
        a9 = b9 ^ ((~b5) & b6);

        a10 = b10 ^ ((~b11) & b12);
        a11 = b11 ^ ((~b12) & b13);
        a12 = b12 ^ ((~b13) & b14);
        a13 = b13 ^ ((~b14) & b10);
        a14 = b14 ^ ((~b10) & b11);

        a15 = b15 ^ ((~b16) & b17);
        a16 = b16 ^ ((~b17) & b18);
        a17 = b17 ^ ((~b18) & b19);
        a18 = b18 ^ ((~b19) & b15);
        a19 = b19 ^ ((~b15) & b16);

        a20 = b20 ^ ((~b21) & b22);
        a21 = b21 ^ ((~b22) & b23);
        a22 = b22 ^ ((~b23) & b24);
        a23 = b23 ^ ((~b24) & b20);
        a24 = b24 ^ ((~b20) & b21);
    }

    st[0] = a0;   st[1] = a1;   st[2] = a2;   st[3] = a3;   st[4] = a4;
    st[5] = a5;   st[6] = a6;   st[7] = a7;   st[8] = a8;   st[9] = a9;
    st[10] = a10; st[11] = a11; st[12] = a12; st[13] = a13; st[14] = a14;
    st[15] = a15; st[16] = a16; st[17] = a17; st[18] = a18; st[19] = a19;
    st[20] = a20; st[21] = a21; st[22] = a22; st[23] = a23; st[24] = a24;
}

inline fn shake_absorb_squeeze(rate: i64, msg: const u8[:], out_len: i64) -> u8[64] {
    var st: u64[32] = [0; 32];
    let lanes = if rate == 168 { 21 } else { 17 };
    let n = msg.len;
    let n8 = n >> 3;
    var lane: i64 = 0;
    for q in 0..n8 {
        let o0 = q << 3;
        let o1 = o0 + 1; let o2 = o0 + 2; let o3 = o0 + 3;
        let o4 = o0 + 4; let o5 = o0 + 5; let o6 = o0 + 6; let o7 = o0 + 7;
        if o0 >= 0 && o1 < n && o2 < n && o3 < n && o4 < n && o5 < n && o6 < n && o7 < n {
            let w: u64 = (msg[o0] as u64)
                | ((msg[o1] as u64) << 8)
                | ((msg[o2] as u64) << 16)
                | ((msg[o3] as u64) << 24)
                | ((msg[o4] as u64) << 32)
                | ((msg[o5] as u64) << 40)
                | ((msg[o6] as u64) << 48)
                | ((msg[o7] as u64) << 56);
            st[lane & 31] ^= w;
            lane += 1;
            if lane == lanes {
                keccak_f1600(st);
                lane = 0;
            }
        }
    }
    var tail_w: u64 = 0;
    var shift:  i64 = 0;
    for i in (n8 << 3)..n {
        tail_w |= (msg[i] as u64) << shift;
        shift += 8;
    }
    st[lane & 31] ^= tail_w ^ ((0x1F as u64) << shift);
    st[(lanes - 1) & 31] ^= (0x80 as u64) << 56;
    keccak_f1600(st);

    var out: u8[64] = [0; 64];
    for i in 0..out_len {
        out[i & 63] = ((st[(i >> 3) & 31] >> ((i & 7) << 3)) & 0xFF) as! u8;
    }
    return out;
}
