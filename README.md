# k-digest-integrity

K0317 · 资源完整性清单 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

W3C 子资源完整性 (SRI) 校验器，内置真实 SHA-256 计算，解析 sha256-<hex> 清单并严格拒绝未知算法（绝不自动降级）与单字节篡改。

## 架构与安装

根门面 [`digest_integrity.k`](digest_integrity.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import digest_integrity;`：

```sh
k add kense-labs/k-digest-integrity --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](digest_integrity.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖合法 sha256 摘要、篡改资源、错误摘要与 md5/sha1 未知算法共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
