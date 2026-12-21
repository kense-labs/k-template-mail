# 多部分邮件模板接口草案

建议导入名为 `template_mail`。以下为讨论用伪签名，未承诺 K ABI。

```text
compose_mail(from_addr: const u8[:], to_addr: const u8[:], subject: const u8[:], text_body: const u8[:], html_body: const u8[:], out: ComposedMail&) -> i64
compose_plain_mail(from_addr: const u8[:], to_addr: const u8[:], subject: const u8[:], text_body: const u8[:], out: ComposedMail&) -> i64
compose_mail_with_reply_to(from_addr: const u8[:], to_addr: const u8[:], reply_to: const u8[:], subject: const u8[:], text_body: const u8[:], html_body: const u8[:], out: ComposedMail&) -> i64
is_valid_address(addr: const u8[:]) -> bool
has_header_injection(s: const u8[:]) -> bool
mail_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模板源与变量表，首个夹具使用「为多部分邮件模板构造最小有效模板源与变量表，调用 compose_mail。对照组覆盖空变量、嵌套列表和带引号数据」 |
| 成功 | 返回渲染结果及诊断，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。递归超过预算时停止 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
