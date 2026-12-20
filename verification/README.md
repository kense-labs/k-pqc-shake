# 有限域契约验证

- 实现提交 `58e4856831e0437f4087200c1f53e26ef56826a7`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为FIPS 202 SHAKE128/SHAKE256 可扩展输出 XOF：纯 K 完整 Keccak-f[1600] 24 轮海绵置换、域分隔符 0x1F 与任意输出长度挤压，精确匹配 NIST 官方测试向量。
- [独立判据及枚举](model.k) 生成 72 个观察值，期望为真的有 24 个，为假的有 48 个。
- 输入边界为安全强度 (64/128/256/512) x 输入向量 (""/"abc"/"pqc") x 输出长度 (0/1/16/32/64/65) 共 72 组状态。
- 契约文件 SHA-256 为 `97a685b714633a8a21176795712ea77edbb1e45f6d8939d51ed69cf0c4dad355`。

## 结果

```text
states: 143 generated, 72 distinct, 0 left on queue, depth 2
actions (times enabled): Done=71 Evaluate=71
VERDICT: PASS
states: 145 generated, 73 distinct, 0 left on queue, depth 2
actions (times enabled): Done=72 Evaluate=72
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if out_len <= 0 || out_len > 64 {` 改为 `    if out_len <= 0 || out_len >= 64 {` 后，第 22 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
