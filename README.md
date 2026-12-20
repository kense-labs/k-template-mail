# k-template-mail

K0367 · 多部分邮件模板 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

多部分邮件模板合成器，构建带 From/To/Subject 与 multipart/alternative (text/plain + text/html) 的规范 MIME 邮件，严格阻断邮件头 CRLF 注入。

## 架构与安装

根门面 [`template_mail.k`](template_mail.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import template_mail;`：

```sh
k add kense-labs/k-template-mail --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](template_mail.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖合法发件人/收件人/主题、头部换行注入、缺失 @ 地址与空正文共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
