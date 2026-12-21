# 有限域契约验证

- 实现提交 `8d98702f8db8cbd1b3580c42bcebb7c0fc44ce76`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为TLS 1.3 后量子混合密钥共享：0x11EC (X25519MLKEM768) / 0x11EB (SecP256r1MLKEM768) / 0x11ED KeyShareEntry 线格式编解码、精确长度校验及抗降级保护。
- [独立判据及枚举](model.k) 生成 40 个观察值，期望为真的有 14 个，为假的有 26 个。
- 输入边界为NamedGroup (0x001D/0x11EB/0x11EC/0x11ED/0x9999) x 角色 (0=Client/1=Server) x 长度模式 (0=准确/1=截断) x 策略 require_pqc (0..1) 共 40 组状态。
- 契约文件 SHA-256 为 `c9f66df3b276746079a159109e9230f2f9aa01adb6ea523410125b821186d31b`。

## 结果

```text
states: 79 generated, 40 distinct, 0 left on queue, depth 2
actions (times enabled): Done=39 Evaluate=39
VERDICT: PASS
states: 81 generated, 41 distinct, 0 left on queue, depth 2
actions (times enabled): Done=40 Evaluate=40
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if require_pqc && !pqc_tls_core::is_hybrid_pqc(group) {` 改为 `    if require_pqc && pqc_tls_core::is_hybrid_pqc(group) {` 后，第 1 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
