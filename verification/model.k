import std;
import pqc_tls from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let groups: i64[5] = [0x001D, 0x11EB, 0x11EC, 0x11ED, 0x9999];
    var idx: i64 = 0;
    for gi in 0..5 {
        let g = groups[gi];
        let supported = gi < 4;
        let is_pqc = gi >= 1 && gi <= 3;
        for srv in 0..2 {
            let is_srv = srv == 1;
            let exact_len = if g == 0x001D { 32 } else if g == 0x11EC { if is_srv { 1120 } else { 1216 } } else if g == 0x11EB { if is_srv { 1153 } else { 1249 } } else if g == 0x11ED { 1665 } else { 32 };
            for len_bad in 0..2 {
                let off_len = if len_bad == 0 { exact_len } else { exact_len - 1 };
                let hdr = pqc_tls::encode_keyshare_header(g, off_len);
                for req in 0..2 {
                    let require_pqc = req == 1;
                    let res = pqc_tls::negotiate_keyshare(hdr[..], is_srv, require_pqc);
                    let exp = supported && (!require_pqc || is_pqc) && len_bad == 0;
                    let post = if exp {
                        res.rc == 0 && res.selected_group == g && res.expected_len == exact_len && res.is_pqc == is_pqc
                    } else if !supported {
                        res.rc == 2
                    } else if require_pqc && !is_pqc {
                        res.rc == 3
                    } else {
                        res.rc == 4
                    };
                    law(idx, exp, res.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
