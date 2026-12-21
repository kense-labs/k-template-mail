namespace template_mail;

import std;
import .internal.template_mail_core;

struct ComposedMail {
    mime:  u8[..511] = "",
    parts: i64       = 0,
}

inline fn mail_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "header_injection_blocked"; }
    if rc == 2 { return "invalid_address"; }
    if rc == 3 { return "empty_subject_or_body"; }
    return "message_too_large";
}

inline fn compose_mail(from_addr: const u8[:], to_addr: const u8[:], subject: const u8[:], text_body: const u8[:], html_body: const u8[:], out: ComposedMail&) -> i64 {
    out = ComposedMail { .. };
    if template_mail_core::has_crlf(from_addr) || template_mail_core::has_crlf(to_addr) || template_mail_core::has_crlf(subject) {
        return 1;
    }
    if !template_mail_core::valid_addr(from_addr) || !template_mail_core::valid_addr(to_addr) {
        return 2;
    }
    if subject.len == 0 || text_body.len == 0 {
        return 3;
    }
    var buf = str("From: ");
    buf.append(from_addr);
    buf.append("\r\nTo: ");
    buf.append(to_addr);
    buf.append("\r\nSubject: ");
    buf.append(subject);
    buf.append("\r\nContent-Type: multipart/alternative; boundary=KMAIL\r\n\r\n--KMAIL\r\n");
    buf.append(text_body);
    var parts: i64 = 1;
    if html_body.len > 0 {
        buf.append("\r\n--KMAIL\r\n");
        buf.append(html_body);
        parts += 1;
    }
    buf.append("\r\n--KMAIL--");
    if buf.len > 511 {
        return 4;
    }
    out = ComposedMail { mime: buf[..], parts: parts };
    return 0;
}
