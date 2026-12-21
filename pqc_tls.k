namespace pqc_tls;

import std;
import .internal.pqc_tls_core;

struct KeyShareResult {
    ok:             bool  = false,
    rc:             i64   = 0,
    selected_group: i64   = 0,
    expected_len:   i64   = 0,
    wire_header:    u8[4] = [0; 4],
    is_pqc:         bool  = false,
}

fn tls_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed TLS KeyShareEntry header (need 4 bytes)"; }
    if rc == 2 { return "unsupported TLS NamedGroup identifier"; }
    if rc == 3 { return "downgrade attack blocked: classical group rejected under PQC-required policy"; }
    if rc == 4 { return "KeyShareEntry length mismatch for negotiated group and role"; }
    return "unknown tls pqc error";
}

inline fn encode_keyshare_header(group: i64, share_len: i64) -> u8[4] {
    return pqc_tls_core::encode_header(group, share_len);
}

// Parse wire KeyShareEntry header and negotiate with downgrade & length protection
inline fn negotiate_keyshare(header: const u8[:], is_server_share: bool, require_pqc: bool) -> KeyShareResult {
    if header.len != 4 {
        return KeyShareResult { ok: false, rc: 1, .. };
    }
    let group = pqc_tls_core::decode_u16_be(header[0], header[1]);
    let offered_len = pqc_tls_core::decode_u16_be(header[2], header[3]);
    if !pqc_tls_core::is_supported_group(group) {
        return KeyShareResult { ok: false, rc: 2, selected_group: group, .. };
    }
    if require_pqc && !pqc_tls_core::is_hybrid_pqc(group) {
        return KeyShareResult { ok: false, rc: 3, selected_group: group, is_pqc: false, .. };
    }
    let want_len = pqc_tls_core::expected_share_len(group, is_server_share);
    let pqc = pqc_tls_core::is_hybrid_pqc(group);
    if offered_len != want_len {
        return KeyShareResult { ok: false, rc: 4, selected_group: group, expected_len: want_len, is_pqc: pqc, .. };
    }
    var enc: u8[4] = [header[0], header[1], header[2], header[3]];
    return KeyShareResult {
        ok:             true,
        rc:             0,
        selected_group: group,
        expected_len:   want_len,
        wire_header:    enc,
        is_pqc:         pqc,
    };
}
