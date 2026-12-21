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

inline fn has_header_injection(s: const u8[:]) -> bool {
    return template_mail_core::has_crlf(s);
}

inline fn is_valid_address(addr: const u8[:]) -> bool {
    return !template_mail_core::has_crlf(addr) && template_mail_core::valid_addr(addr);
}

inline fn push_slice(dst: u8[..511]&, s: const u8[:]) {
    for i in s.len { dst.push(s[i]); }
}

inline fn compose_mail_with_reply_to(
    from_addr: const u8[:],
    to_addr: const u8[:],
    reply_to: const u8[:],
    subject: const u8[:],
    text_body: const u8[:],
    html_body: const u8[:],
    out: ComposedMail&,
) -> i64 {
    out.mime = "";
    out.parts = 0;
    if template_mail_core::has_crlf(from_addr) || template_mail_core::has_crlf(to_addr) || template_mail_core::has_crlf(reply_to) || template_mail_core::has_crlf(subject) {
        return 1;
    }
    if !template_mail_core::valid_addr(from_addr) || !template_mail_core::valid_addr(to_addr) {
        return 2;
    }
    if reply_to.len > 0 && !template_mail_core::valid_addr(reply_to) {
        return 2;
    }
    if subject.len == 0 || text_body.len == 0 {
        return 3;
    }
    let reply_extra = if reply_to.len > 0 { 12 + reply_to.len } else { 0 };
    let html_extra = if html_body.len > 0 { 11 + html_body.len } else { 0 };
    let total = 6 + from_addr.len + 6 + to_addr.len + reply_extra + 11 + subject.len + 67 + text_body.len + html_extra + 11;
    if total > 511 {
        return 4;
    }
    push_slice(out.mime, "From: ");
    push_slice(out.mime, from_addr);
    push_slice(out.mime, "\r\nTo: ");
    push_slice(out.mime, to_addr);
    if reply_to.len > 0 {
        push_slice(out.mime, "\r\nReply-To: ");
        push_slice(out.mime, reply_to);
    }
    push_slice(out.mime, "\r\nSubject: ");
    push_slice(out.mime, subject);
    push_slice(out.mime, "\r\nContent-Type: multipart/alternative; boundary=KMAIL\r\n\r\n--KMAIL\r\n");
    push_slice(out.mime, text_body);
    var parts: i64 = 1;
    if html_body.len > 0 {
        push_slice(out.mime, "\r\n--KMAIL\r\n");
        push_slice(out.mime, html_body);
        parts += 1;
    }
    push_slice(out.mime, "\r\n--KMAIL--");
    out.parts = parts;
    return 0;
}

inline fn compose_mail(from_addr: const u8[:], to_addr: const u8[:], subject: const u8[:], text_body: const u8[:], html_body: const u8[:], out: ComposedMail&) -> i64 {
    return compose_mail_with_reply_to(from_addr, to_addr, "", subject, text_body, html_body, out);
}

inline fn compose_plain_mail(from_addr: const u8[:], to_addr: const u8[:], subject: const u8[:], text_body: const u8[:], out: ComposedMail&) -> i64 {
    return compose_mail_with_reply_to(from_addr, to_addr, "", subject, text_body, "", out);
}
