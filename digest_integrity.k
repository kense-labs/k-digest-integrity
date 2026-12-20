namespace digest_integrity;

import std;
import .internal.digest_integrity_core;

struct IntegrityVerdict {
    verified:     bool   = false,
    computed_hex: u8[64] = [0; 64],
}

fn integrity_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed_sri"; }
    if rc == 2 { return "unsupported_algorithm"; }
    return "digest_mismatch";
}

fn verify_resource(sri: const u8[:], payload: const u8[:], out: IntegrityVerdict&) -> i64 {
    out = IntegrityVerdict { .. };
    let alg, expected_hex, ok = split_once(sri, '-');
    if !ok {
        return 1;
    }
    if alg != "sha256" {
        return 2;
    }
    if expected_hex.len != 64 {
        return 1;
    }
    var got: u8[64] = [0; 64];
    digest_integrity_core::sha256_hex(payload, got);
    var diff: u8 = 0;
    for i in 64 {
        diff |= got[i] ^ expected_hex[i];
    }
    if diff != 0 {
        out.computed_hex = got;
        return 3;
    }
    out = IntegrityVerdict { verified: true, computed_hex: got };
    return 0;
}
