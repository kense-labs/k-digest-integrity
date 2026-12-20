import std;
import digest_integrity from "..";

fn main() {
    // Official NIST SHA-256("abc") = ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
    let sri_abc = "sha256-ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad";
    var v = digest_integrity::IntegrityVerdict { .. };
    assert(digest_integrity::verify_resource(sri_abc, "abc", v) == 0 && v.verified);

    // Tampered payload rejected
    assert(digest_integrity::verify_resource(sri_abc, "abd", v) == 3 && !v.verified);

    // Unknown algorithm rejected without downgrade
    let rc_u = digest_integrity::verify_resource("md5-ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad", "abc", v);
    assert(rc_u == 2 && digest_integrity::integrity_diagnostic(rc_u) == "unsupported_algorithm");

    // Malformed SRI (missing '-', wrong hex len) & mismatch diagnostic
    assert(digest_integrity::verify_resource("nohyphen", "abc", v) == 1);
    assert(digest_integrity::verify_resource("sha256-short", "abc", v) == 1);
    assert(digest_integrity::integrity_diagnostic(3) == "digest_mismatch");
    print("E2E OK");
}
