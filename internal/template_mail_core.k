namespace template_mail_core;

import std;

inline fn has_crlf(s: const u8[:]) -> bool {
    for i in s.len {
        if s[i] == 10 || s[i] == 13 {
            return true;
        }
    }
    return false;
}

inline fn valid_addr(addr: const u8[:]) -> bool {
    let at = find(addr, "@");
    return addr.len >= 3 && addr.len <= 63 && at > 0 && at + 1 < addr.len;
}
