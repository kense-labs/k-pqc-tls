import std;
import pqc_tls from "..";

fn main() {
    // 01. Valid TLS 1.3 X25519MLKEM768 (0x11EC) ClientHello (1216B) & ServerHello (1120B)
    let ch = pqc_tls::encode_keyshare_header(0x11EC, 1216);
    let r_ch = pqc_tls::negotiate_keyshare(ch[..], false, true);
    assert(r_ch.ok && r_ch.rc == 0 && r_ch.selected_group == 0x11EC && r_ch.expected_len == 1216 && r_ch.is_pqc);
    assert(r_ch.wire_header[0] == 0x11 && r_ch.wire_header[1] == 0xEC);

    let sh = pqc_tls::encode_keyshare_header(0x11EC, 1120);
    let r_sh = pqc_tls::negotiate_keyshare(sh[..], true, true);
    assert(r_sh.ok && r_sh.expected_len == 1120 && r_sh.is_pqc);

    // 02. Downgrade to classical X25519 (0x001D) blocked under require_pqc=true
    let cls = pqc_tls::encode_keyshare_header(0x001D, 32);
    let r_dg = pqc_tls::negotiate_keyshare(cls[..], false, true);
    assert(!r_dg.ok && r_dg.rc == 3);
    assert(pqc_tls::tls_diagnostic(r_dg.rc) == "downgrade attack blocked: classical group rejected under PQC-required policy");

    // 03. Truncated hybrid share rejected; classical allowed when require_pqc=false
    let bad_len = pqc_tls::encode_keyshare_header(0x11EB, 1000);
    let r_bl = pqc_tls::negotiate_keyshare(bad_len[..], false, true);
    assert(!r_bl.ok && r_bl.rc == 4 && r_bl.expected_len == 1249);
    let r_cls_ok = pqc_tls::negotiate_keyshare(cls[..], false, false);
    assert(r_cls_ok.ok && !r_cls_ok.is_pqc);

    let p384 = pqc_tls::encode_keyshare_header(0x11ED, 1665);
    let r_384 = pqc_tls::negotiate_keyshare(p384[..], false, true);
    assert(r_384.ok && r_384.expected_len == 1665 && r_384.is_pqc);
    let short_h: u8[2] = [0x11, 0xEC];
    assert(!pqc_tls::negotiate_keyshare(short_h[..], false, true).ok);
    let unk_g = pqc_tls::encode_keyshare_header(0x9999, 32);
    let r_ug = pqc_tls::negotiate_keyshare(unk_g[..], false, true);
    assert(!r_ug.ok && r_ug.rc == 2);
    assert(pqc_tls::tls_diagnostic(4) == "KeyShareEntry length mismatch for negotiated group and role");
    assert(pqc_tls::tls_diagnostic(99) == "unknown tls pqc error");
    print("E2E OK");
}
