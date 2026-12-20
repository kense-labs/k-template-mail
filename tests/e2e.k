import std;
import template_mail from "..";

fn main() {
    var m = template_mail::ComposedMail { .. };
    assert(template_mail::compose_mail("a@k.dev", "b@k.dev", "Welcome", "Hello", "<p>Hello</p>", m) == 0);
    assert(m.parts == 2 && find(m.mime[..], "Subject: Welcome") > 0 && ends_with(m.mime[..], "--KMAIL--"));

    // CRLF header injection blocked
    let rc_inj = template_mail::compose_mail("a@k.dev", "b@k.dev", "Hi\r\nBcc: evil@x", "Hello", "", m);
    assert(rc_inj == 1 && template_mail::mail_diagnostic(rc_inj) == "header_injection_blocked" && m.parts == 0);
    print("E2E OK");
}
