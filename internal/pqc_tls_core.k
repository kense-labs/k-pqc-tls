namespace pqc_tls_core;

import std;

let GROUP_X25519:              i64 = 0x001D;
let GROUP_SECP256R1_MLKEM768:  i64 = 0x11EB;
let GROUP_X25519_MLKEM768:     i64 = 0x11EC;
let GROUP_SECP384R1_MLKEM1024: i64 = 0x11ED;

fn is_supported_group(g: i64) -> bool {
    return g == GROUP_X25519 || g == GROUP_SECP256R1_MLKEM768 || g == GROUP_X25519_MLKEM768 || g == GROUP_SECP384R1_MLKEM1024;
}

fn is_hybrid_pqc(g: i64) -> bool {
    return g == GROUP_SECP256R1_MLKEM768 || g == GROUP_X25519_MLKEM768 || g == GROUP_SECP384R1_MLKEM1024;
}

// Exact IETF TLS 1.3 KeyShareEntry key_exchange byte lengths
fn expected_share_len(g: i64, is_server: bool) -> i64 {
    if g == GROUP_X25519 { return 32; }
    if g == GROUP_X25519_MLKEM768 { return if is_server { 1120 } else { 1216 }; }
    if g == GROUP_SECP256R1_MLKEM768 { return if is_server { 1153 } else { 1249 }; }
    if g == GROUP_SECP384R1_MLKEM1024 { return if is_server { 1665 } else { 1665 }; }
    return 0;
}

// Wire encode 4-byte TLS KeyShareEntry header: uint16 named_group || uint16 key_exchange_len (big-endian)
fn encode_header(group: i64, share_len: i64) -> u8[4] {
    var h: u8[4] = [0; 4];
    h[0] = ((group >> 8) & 0xFF) as! u8;
    h[1] = (group & 0xFF) as! u8;
    h[2] = ((share_len >> 8) & 0xFF) as! u8;
    h[3] = (share_len & 0xFF) as! u8;
    return h;
}

fn decode_u16_be(b0: u8, b1: u8) -> i64 {
    return ((b0 as i64) << 8) | (b1 as i64);
}
