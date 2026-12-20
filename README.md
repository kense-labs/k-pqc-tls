# k-pqc-tls

K2010 · 后量子传输密钥共享 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

TLS 1.3 后量子混合密钥共享：0x11EC (X25519MLKEM768) / 0x11EB (SecP256r1MLKEM768) / 0x11ED KeyShareEntry 线格式编解码、精确长度校验及抗降级保护。

## 架构与安装

根门面 [`pqc_tls.k`](pqc_tls.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import pqc_tls;`：

```sh
k add kense-labs/k-pqc-tls --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](pqc_tls.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：NamedGroup (0x001D/0x11EB/0x11EC/0x11ED/0x9999) x 角色 (0=Client/1=Server) x 长度模式 (0=准确/1=截断) x 策略 require_pqc (0..1) 共 40 组状态。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
