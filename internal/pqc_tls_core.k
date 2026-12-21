namespace pqc_tls_core;

import std;

let GROUP_X25519:              i64 = 0x001D;
let GROUP_SECP256R1_MLKEM768:  i64 = 0x11EB;
let GROUP_X25519_MLKEM768:     i64 = 0x11EC;
let GROUP_SECP384R1_MLKEM1024: i64 = 0x11ED;

let SRV_PQC_LEN: i64[4] = [1153, 1120, 1665, 0];
let CLI_PQC_LEN: i64[4] = [1249, 1216, 1665, 0];

inline fn is_hybrid_pqc(g: i64) -> bool {
    return g >= 0x11EB && g <= 0x11ED;
}

inline fn is_supported_group(g: i64) -> bool {
    return g == 0x001D || (g >= 0x11EB && g <= 0x11ED);
}

// Branchless IETF TLS 1.3 KeyShareEntry key_exchange byte lengths (0 BCE, 0 branches!)
inline fn expected_share_len(g: i64, is_server: bool) -> i64 {
    let idx = (g - 0x11EB) & 3;
    let pqc_len = if is_server { SRV_PQC_LEN[idx] } else { CLI_PQC_LEN[idx] };
    return if g == 0x001D { 32 } else { pqc_len };
}

// Wire encode 4-byte TLS KeyShareEntry header: uint16 named_group || uint16 key_exchange_len (big-endian)
inline fn encode_header(group: i64, share_len: i64) -> u8[4] {
    return [
        ((group >> 8) & 0xFF) as! u8,
        (group & 0xFF) as! u8,
        ((share_len >> 8) & 0xFF) as! u8,
        (share_len & 0xFF) as! u8,
    ];
}

inline fn decode_u16_be(b0: u8, b1: u8) -> i64 {
    return ((b0 as i64) << 8) | (b1 as i64);
}
