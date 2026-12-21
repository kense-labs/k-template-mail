import std;
import template_mail from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for from_ok in 2 {
        for inj in 2 {
            for body_ok in 2 {
                for has_html in 2 {
                    let frm = if from_ok == 1 { "a@k.dev" } else { "invalid" };
                    let subj = if inj == 1 { "Hi\nBcc: x@y" } else { "Notice" };
                    let txt = if body_ok == 1 { "plain" } else { "" };
                    let html = if has_html == 1 { "<b>hi</b>" } else { "" };
                    let expected = from_ok == 1 && inj == 0 && body_ok == 1;
                    var m = template_mail::ComposedMail { .. };
                    let rc = template_mail::compose_mail(frm, "u@k.dev", subj, txt, html, m);
                    let actual = rc == 0;
                    let post = if expected {
                        m.parts == 1 + has_html && ends_with(m.mime[..], "--KMAIL--")
                    } else {
                        m.parts == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
    var m2 = template_mail::ComposedMail { .. };
    let rc2 = template_mail::compose_mail_with_reply_to("a@k.dev", "b@k.dev", "r@k.dev", "Hi", "Body", "", m2);
    let ok2 = m2.parts == 1 && template_mail::is_valid_address("r@k.dev") && !template_mail::has_header_injection("Hi");
    law(idx, true, rc2 == 0, ok2);
}
