# ReferenceZhangjingruMgbhe

「随身翻译器」原生 iOS 应用（SwiftUI，Plan J：六边形端口与多入口应用）。

## 功能概览

- 文本翻译：语言对、自动检测、离线词典、云端服务回退、音译、语境信息、译文收藏、朗读、PDF 导出。
- 相机翻译：AVFoundation 取景、相册导入、四角裁剪、设备端 Vision 文字识别、云端 OCR 可选。
- AR 实时翻译：ARKit 画面识别与演示卡片。
- 语音与对话翻译：Speech 框架识别、系统语音合成、双向对话与反馈。
- AI 助手：本地智能回退；配置 OpenAI 兼容服务后使用云端流式回答。
- 历史、收藏与阅读模式：本地文件持久化、搜索、多选、侧滑、分享与 PDF 导出。
- 新闻阅读：频道选择、示例内容或自有新闻接口、文章详情与译文切换。
- 订阅与会员：StoreKit 2、全屏付费墙、恢复购买。
- 设置：语言、模型、主题、应用图标、离线语言包、隐私、服务密钥、Siri 快捷指令、键盘指南、设备详情。
- 系统集成：URL Scheme 深链、App Intents / Siri 快捷指令。
- 无账号登录，不需要登录即可使用；翻译数据保存在本机。

## 架构

按 `架构方案.md`（Plan J）组织：

- `Sources/BusinessModels`：记录实体、变更、快照、校验规则、端口协议。
- `Sources/InboundPorts`、`Sources/ApplicationCore`、`Sources/OutboundAdapters`：应用服务与功能门面。
- `Sources/Persistence`：带版本的原子 JSON 文件存储与离线词典。
- `Sources/Networking`：云端翻译、本地引擎、远端读取。
- `Sources/Presentation`：页面、路由、状态与系统集成。
- `Sources/DesignSystem`：语义色主题与通用组件。
- `Sources/ApplicationRoot`：App 入口与组合根。

所有自定义类型、函数、属性、参数与局部变量遵循项目缩写 `PTR` 的命名约定。

## 构建

```bash
xcodegen generate
xcodebuild -project ReferenceZhangjingruMgbhe.xcodeproj \
  -scheme ReferenceZhangjingruMgbhe \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  -derivedDataPath build/DerivedData build
```

- 最低系统版本：iOS 16.6
- Swift 6.0，开启严格并发检查
- Bundle ID：`com.translation.offline.mist`
- 显示名：`随身翻译器`
- 调试用 StoreKit 配置：`StoreKit/Subscriptions.storekit`

## 服务配置

应用默认使用内置离线词典，无需配置即可完成常用短语翻译。云端能力需要使用者自行提供：

- Google Cloud Translation / Microsoft Translator 密钥；
- OpenAI 兼容 AI 端点与密钥；
- 可选云端 OCR；
- 可选新闻接口。

请在应用「设置 → 服务与密钥」中填写。密钥保存在系统钥匙串中。

## 验证

- 单元测试：`build/unittest.log`
- UI 测试：`build/uitest-full.log`
- 证据与截图：`Verification/`
- 交付报告：`阶段四校验报告.md`

## 已知限制

- 无原始应用参考截图，不宣称逐像素还原。
- SharePlay 通话翻译需要系统群组会话权限，当前构建仅提供应用内演示。
- 云端翻译、AI、OCR 与新闻接口需要使用者自行配置凭据；未配置时使用离线词典与内置示例内容。
- 真人视觉复核需要在可查看图片的环境中完成（当前自动化环境无法读取图片）。
