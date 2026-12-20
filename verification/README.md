# 有限域契约验证

- 实现提交 `7f5135e985a5017eb5c2c0de5dfae9ec09fca9f7`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为多部分邮件模板合成器，构建带 From/To/Subject 与 multipart/alternative (text/plain + text/html) 的规范 MIME 邮件，严格阻断邮件头 CRLF 注入。
- [独立判据及枚举](model.k) 生成 16 个观察值，期望为真的有 2 个，为假的有 14 个。
- 输入边界为覆盖合法发件人/收件人/主题、头部换行注入、缺失 @ 地址与空正文共 32 组样本。
- 契约文件 SHA-256 为 `b88fdf669fcd9279e226b56a614af8891aff254ea0bcdcdbf16d1412837d2130`。

## 结果

```text
states: 31 generated, 16 distinct, 0 left on queue, depth 2
actions (times enabled): Done=15 Evaluate=15
VERDICT: PASS
states: 33 generated, 17 distinct, 0 left on queue, depth 2
actions (times enabled): Done=16 Evaluate=16
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if template_mail_core::has_crlf(from_addr) || template_mail_core::has_crlf(to_addr) || template_mail_core::has_crlf(subject) {` 改为 `if template_mail_core::has_crlf(from_addr) && template_mail_core::has_crlf(to_addr) {` 后，第 14 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
