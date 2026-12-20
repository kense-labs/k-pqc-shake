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

let RHO: i64[25] = [
    0, 1, 62, 28, 27,
    36, 44, 6, 55, 20,
    3, 10, 43, 25, 39,
    41, 45, 15, 21, 8,
    18, 2, 61, 56, 14,
];

fn rotl64(x: u64, n: i64) -> u64 {
    if n == 0 { return x; }
    return (x << n) | (x >> (64 - n));
}

fn keccak_f1600(st_in: u64[25]) -> u64[25] {
    var a = st_in;
    for round in 0..24 {
        // Theta
        var c: u64[5] = [0; 5];
        for x in 0..5 {
            c[x] = a[x] ^ a[x + 5] ^ a[x + 10] ^ a[x + 15] ^ a[x + 20];
        }
        var d: u64[5] = [0; 5];
        for x in 0..5 {
            d[x] = c[(x + 4) % 5] ^ rotl64(c[(x + 1) % 5], 1);
        }
        for y in 0..5 {
            for x in 0..5 {
                a[y * 5 + x] ^= d[x];
            }
        }
        // Rho and Pi
        var b: u64[25] = [0; 25];
        for y in 0..5 {
            for x in 0..5 {
                let idx = y * 5 + x;
                let nx = y;
                let ny = (2 * x + 3 * y) % 5;
                b[ny * 5 + nx] = rotl64(a[idx], RHO[idx]);
            }
        }
        // Chi
        for y in 0..5 {
            for x in 0..5 {
                let row = y * 5;
                a[row + x] = b[row + x] ^ ((~b[row + ((x + 1) % 5)]) & b[row + ((x + 2) % 5)]);
            }
        }
        // Iota
        a[0] ^= RC[round];
    }
    return a;
}

fn shake_absorb_squeeze(rate: i64, msg: const u8[:], out_len: i64) -> u8[64] {
    var st:  u64[25] = [0; 25];
    var pos: i64     = 0;
    // Absorb full blocks
    while pos + rate <= msg.len {
        for i in 0..rate {
            let lane = i / 8;
            let shift = (i % 8) * 8;
            st[lane] ^= (msg[pos + i] as u64) << shift;
        }
        st = keccak_f1600(st);
        pos += rate;
    }
    // Absorb tail + SHAKE domain separator 0x1F + pad10*1 0x80
    var rem: i64 = 0;
    while pos + rem < msg.len {
        let lane = rem / 8;
        let shift = (rem % 8) * 8;
        st[lane] ^= (msg[pos + rem] as u64) << shift;
        rem += 1;
    }
    st[rem / 8] ^= (0x1F as u64) << ((rem % 8) * 8);
    let last = rate - 1;
    st[last / 8] ^= (0x80 as u64) << ((last % 8) * 8);
    st = keccak_f1600(st);

    // Squeeze up to 64 bytes (all <= rate=136/168)
    var out: u8[64] = [0; 64];
    for i in 0..out_len {
        let lane = i / 8;
        let shift = (i % 8) * 8;
        out[i] = ((st[lane] >> shift) & 0xFF) as! u8;
    }
    return out;
}
