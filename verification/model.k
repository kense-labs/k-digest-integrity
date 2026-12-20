import std;
import digest_integrity from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    // SHA-256("") = e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
    // SHA-256("abc") = ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
    let h_empty = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855";
    let h_abc = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad";
    var idx: i64 = 0;
    for alg_i in 3 {
        for pay_i in 2 {
            for dig_i in 2 {
                for flip in 2 {
                    var sri = str(if alg_i == 0 { "sha256-" } else if alg_i == 1 { "md5-" } else { "sha1-" });
                    sri.append(if dig_i == 0 { h_empty } else { h_abc });
                    if flip == 1 {
                        sri[sri.len - 1] = if sri[sri.len - 1] == 48 { 49 } else { 48 };
                    }
                    let pay = if pay_i == 0 { "" } else { "abc" };
                    let expected = alg_i == 0 && pay_i == dig_i && flip == 0;
                    var v = digest_integrity::IntegrityVerdict { .. };
                    let rc = digest_integrity::verify_resource(sri[..], pay, v);
                    let actual = rc == 0;
                    let post = if expected { v.verified } else { !v.verified && rc != 0 };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
