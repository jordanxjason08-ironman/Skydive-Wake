# Skydive Wake

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

原生桌面App：Mac版为Apple Silicon/macOS26+；Windows版为WPF托盘测试版（Windows10 2004+/11 x64）。adaptive在此表示两个原生桌面平台，不是手机或网页。Windows真实Skydive/麦克风硬件与CPU验证仍未完成，状态见Windows发布证据。

## Stack

用户已确认：SwiftUI/AppKit + 既有本地 sherpa-onnx 运行库及中英流式模型。无需用户安装 Python，不调用云端 ASR。

## Users

已具备 Skydive 使用资格并在Mac或Windows安装了ChatGPT/Skydive，希望通过说话开启语音、免去手动动作的用户。

## Product Purpose

低 CPU/低功耗是用户新增的核心要求，需分状态实测且不增加漏唤醒。菜单栏常驻，用户设置中文或中英混合唤醒词，例如“你好”或“唤醒 Skydive”。关闭设置窗口后持续待命；已有 Skydive 语音会话时不操作，打字模式继续监听，命中后开启现有窗口语音。未开启时识别到词就打开并确认语音收听。

## Operating Context

现有网页原型已验证句内检测、真实 Skydive 语音启动与连续监督。正式 App 复用行为并替换本机绝对路径、Python 依赖和个人校准文件。麦克风与辅助功能权限由系统和用户管理。

## Capabilities and Constraints

- 用户已确认免费开源，项目自有代码采用 MIT。第三方模型和运行库保持各自许可证。
- 首版提供菜单、设置、词修改与持久化、状态和试说反馈、暂停/继续、退出；关闭设置不退出。
- 不保存原始录音或对话，不随包分发个人数据；默认无网络识别接口、账户或收费。
- 0.1.1按用户反馈区分打字和语音：打字模式继续本地监听，命中后在现有窗口开启语音；已有静音/连接/语音会话保持原状。
- 用户已选 B 紧凑菜单面板，原生 SwiftUI/AppKit 已实现；设计系统见 DESIGN.md。
- 当前仅有 Apple Development 身份，没有 Developer ID；公开签名、公证是待解决的发布前置项，不冒充已完成。

## Evidence on Hand

原生 WakeCore 的10项测试通过，覆盖配置、句内匹配、热词传递、损坏配置和打字/语音状态策略。既有20条校准、5条独立验证及低振幅回归均命中，模型权重未改。用户验收0.1.0后补充打字浮层也要唤醒语音；0.1.1已实际显示打字继续待命、命中并切换现有窗口，用户明确确认“已经进入语音”。本地App和DMG已更新，Developer ID签名和Apple公证尚未完成；公开测试版的下载与发布状态以README和GitHub Releases为准。验证范围见docs/validation/typing-voice-0.1.1.md。

## Product Principles

- 用户清楚知道当前是否在收听，暂停和退出真正停止采集。
- 已有语音会话保持原状，打字模式命中后可进入语音，未知结果给出具体处理建议。
- 设置简单，配置与识别实际使用的词保持一致。
- 将本机验证、可移植安装包、签名公证和公开发布分开报告。

Windows extension: WPF settings/NotifyIcon, WASAPI, same C speech bridge/model, actual-control binding, persistent timeout-controlled UIA worker. Manual workflow only; no push-triggered builds. Installer and evidence status are recorded in docs/validation/windows-release-0.2.0.md. No Windows CPU claim is inferred from Mac evidence.
