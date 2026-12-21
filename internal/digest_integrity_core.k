namespace digest_integrity_core;

import std;

let K256: u32[64] = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
];

inline fn ror32(x: u32, n: u32) -> u32 {
    return (x >> n) | (x << (32 - n));
}

inline fn sha256_hex(data: const u8[:], out: u8[64]&) {
    var h: u32[8] = [0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19];
    var msg = str(data);
    msg.push(0x80);
    while (msg.len & 63) != 56 {
        msg.push(0);
    }
    let bits = (data.len as u64) * 8;
    for j in 8 {
        msg.push(((bits >> (8 * (7 - j))) & 0xff) as! u8);
    }
    for blk in msg.len >> 6 {
        var w: u32[64] = [0; 64];
        for i in 16 {
            let o = blk * 64 + i * 4;
            w[(i) & 63] = ((msg[o] as u32) << 24) | ((msg[o + 1] as u32) << 16) | ((msg[o + 2] as u32) << 8) | (msg[o + 3]);
        }
        for i in 16..64 {
            let s0 = ror32(w[(i - 15) & 63], 7) ^ ror32(w[(i - 15) & 63], 18) ^ (w[(i - 15) & 63] >> 3);
            let s1 = ror32(w[(i - 2) & 63], 17) ^ ror32(w[(i - 2) & 63], 19) ^ (w[(i - 2) & 63] >> 10);
            w[(i) & 63] = w[(i - 16) & 63] + s0 + w[(i - 7) & 63] + s1;
        }
        var a = h[0]; var b = h[1]; var c = h[2]; var d = h[3];
        var e = h[4]; var f = h[5]; var g = h[6]; var hh = h[7];
        for i in 64 {
            let s1 = ror32(e, 6) ^ ror32(e, 11) ^ ror32(e, 25);
            let ch = (e & f) ^ ((~e) & g);
            let t1 = hh + s1 + ch + K256[(i) & 63] + w[(i) & 63];
            let s0 = ror32(a, 2) ^ ror32(a, 13) ^ ror32(a, 22);
            let maj = (a & b) ^ (a & c) ^ (b & c);
            let t2 = s0 + maj;
            hh = g; g = f; f = e; e = d + t1;
            d = c; c = b; b = a; a = t1 + t2;
        }
        h[0] += a; h[1] += b; h[2] += c; h[3] += d;
        h[4] += e; h[5] += f; h[6] += g; h[7] += hh;
    }
    let hex = "0123456789abcdef";
    for i in 8 {
        for j in 8 {
            let nib = ((h[(i) & 7] >> ((7 - j) * 4)) & 0x0f) as i64;
            out[(i * 8 + j) & 63] = hex[nib];
        }
    }
}
