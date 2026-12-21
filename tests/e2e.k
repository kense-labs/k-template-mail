import std;
import template_mail from "..";

fn main() {
    var m = template_mail::ComposedMail { .. };
    assert(template_mail::compose_mail("a@k.dev", "b@k.dev", "Welcome", "Hello", "<p>Hello</p>", m) == 0);
    assert(m.parts == 2 && find(m.mime[..], "Subject: Welcome") > 0 && ends_with(m.mime[..], "--KMAIL--"));

    // CRLF header injection blocked
    let rc_inj = template_mail::compose_mail("a@k.dev", "b@k.dev", "Hi\r\nBcc: evil@x", "Hello", "", m);
    assert(rc_inj == 1 && template_mail::mail_diagnostic(rc_inj) == "header_injection_blocked" && m.parts == 0);

    // Invalid address, empty subject/body, oversized message & diagnostics
    assert(template_mail::compose_mail("bad", "b@k.dev", "Sub", "Body", "", m) == 2);
    assert(template_mail::compose_mail("a@k.dev", "b@k.dev", "", "Body", "", m) == 3);
    var big: u8[>..] = [];
    for i in 450 { big.push(97); }
    assert(template_mail::compose_mail("a@k.dev", "b@k.dev", "Sub", big[..], "", m) == 4);
    assert(template_mail::mail_diagnostic(2) == "invalid_address");
    assert(template_mail::mail_diagnostic(3) == "empty_subject_or_body");
    assert(template_mail::mail_diagnostic(4) == "message_too_large");

    // New helpers: is_valid_address, has_header_injection, compose_plain_mail, compose_mail_with_reply_to
    assert(template_mail::is_valid_address("u@k.dev") && !template_mail::is_valid_address("bad"));
    assert(template_mail::has_header_injection("a\r\nb") && !template_mail::has_header_injection("clean"));
    assert(template_mail::compose_plain_mail("a@k.dev", "b@k.dev", "Hi", "Text", m) == 0 && m.parts == 1);
    assert(template_mail::compose_mail_with_reply_to("a@k.dev", "b@k.dev", "r@k.dev", "Hi", "Text", "<b>Hi</b>", m) == 0);
    assert(m.parts == 2 && find(m.mime[..], "Reply-To: r@k.dev") > 0);
    assert(template_mail::compose_mail_with_reply_to("a@k.dev", "b@k.dev", "bad", "Hi", "Text", "", m) == 2);
    print("E2E OK");
}
