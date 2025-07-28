vaultwarden

一个使用 Rust 编写的 Bitwarden 客户端 API 的替代服务器实现，与官方 Bitwarden 客户端兼容，非常适合在运行官方资源密集型服务不太理想的情况下进行自托管部署。

## 特色

提供了几乎完整的 Bitwarden 客户端 API 实现，包括：

- 个人密码库
- 发送功能
- 附件
- 网站图标
- 个人 API 密钥
- 组织功能
- 集合、密码共享、成员角色、群组、事件日志、管理员密码重置、目录连接器、策略
- 多重/双重身份验证
- 认证器、电子邮件、FIDO2 WebAuthn、YubiKey、Duo
- 紧急访问
- Vaultwarden 管理后台
- 修改版 Web Vault 客户端（已打包在我们的容器中）
