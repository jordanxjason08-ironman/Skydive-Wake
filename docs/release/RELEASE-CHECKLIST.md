# Release 状态与操作

- 本地构建与签名校验完成后生成 local DMG 和 SHA-256，供本机测试，不冒充公开公证版本。
- 公布前需要 Developer ID Application 和 notarytool keychain profile；证书/私钥不进入 Git 或聊天。
- 运行 scripts/build-app.sh（指定现有模型与运行库目录），再运行 scripts/notarize.sh。公开流程签嵌套库、App 与 DMG，启用 Hardened Runtime、时间戳、公证和 staple。
- 运行 swift test、原生重放回归、实际麦克风/窗口生命周期和低功耗验证；核对版本、模型摘要、第三方许可、挂载复制测试及 Gatekeeper assessment。
- 公开测试版可在用户明确同意后发布为GitHub Pre-release，显著标明ad-hoc与未公证；正式可信版本仍需先完成上述签名公证。Release附DMG、SHA-256、源码和演示视频，README首屏链接到确切DMG。没有自动push工作流。
- 保留上一版安装包和用户配置，不删除私人实验、个人样本或旧模型。
