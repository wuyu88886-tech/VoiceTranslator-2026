# 声译键盘（VoxKey）— Windows 云端打包与 iPhone 安装指南

本压缩包已内置完整的 **XcodeGen (`project.yml`)** 与 **GitHub Actions (`.github/workflows/ios-build.yml`)** 配置，无需在本地拥有 Mac 即可自动生成 Xcode 工程并编译出 `VoiceTranslator-unsigned.ipa`。

## 工程结构

```text
VoiceTranslator/
├── App/
│   ├── VoiceTranslatorApp.swift
│   ├── Views/
│   │   ├── OnboardingPermissionsView.swift
│   │   ├── VoiceLibraryView.swift
│   │   ├── HistoryListView.swift
│   │   ├── VoiceCloneConsentView.swift
│   │   └── PrivacySettingsView.swift
│   ├── Services/
│   │   ├── PermissionManager.swift
│   │   └── MainAppRecorderFallback.swift
│   └── Resources/
│       └── PrivacyInfo.xcprivacy
├── KeyboardExtension/
│   ├── ReceivedVoiceTranslation/
│   │   ├── ReceivedVoiceTranslationState.swift
│   │   ├── ReceivedVoiceTranslationManager.swift
│   │   └── ReceivedVoiceTranslationView.swift
│   ├── KeyboardViewController.swift
│   ├── KeyboardUI.swift
│   ├── RecordingManager.swift
│   ├── RecognitionManager.swift
│   ├── TranslationManager.swift
│   ├── AudioPreviewManager.swift
│   ├── KeyboardExtension.entitlements
│   └── Info.plist
└── Shared/
    ├── AppGroupStore.swift
    ├── LanguageConfig.swift
    ├── HistoryModel.swift
    ├── TranslationService.swift
    ├── TTSService.swift
    ├── ProsodyAdapter.swift
    ├── AudioQualityChecker.swift
    └── NetworkConfig.swift
```

## 第一步：在 Windows 上上传到 GitHub

1. 将本压缩包解压到一个纯英文路径（例如 `C:\VoxKey`），确认解压后目录中直接包含：
   - `project.yml`
   - `.github/workflows/ios-build.yml`（注意这是隐藏文件夹，上传时务必勾选显示隐藏文件，或用 Git 命令行上传）
   - `App/`
   - `KeyboardExtension/`
   - `Shared/`
2. 登录 GitHub，新建一个仓库（如 `voxkey-ios`，可设为 Private 私有仓库）。
3. 在 Windows PowerShell / Git Bash 中进入 `C:\VoxKey` 执行：

```bash
git init
git add .
git commit -m "init VoiceTranslator iOS"
git branch -M main
git remote add origin https://github.com/你的用户名/voxkey-ios.git
git push -u origin main
```

> 推荐用 Git 命令行上传，因为网页拖拽上传有时会漏掉 `.github` 隐藏目录。

## 第二步：触发云端 macOS 编译并下载 `.ipa`

1. 打开你的 GitHub 仓库 → 点击顶部 **Actions** 标签页。
2. 等待 **Build iOS VoiceTranslator (XcodeGen)** 运行完成（通常 3–6 分钟，绿勾表示成功）。
3. 点进该次构建记录，在底部 **Artifacts** 区域下载 **VoiceTranslator-iOS-IPA**，解压后即可得到 `VoiceTranslator-unsigned.ipa`。
4. 如果某一步报错，直接点开红色步骤复制报错文本发回排查即可。

## 第三步：在 Windows 上安装到 iPhone

### 方式 A：Sideloadly（Windows 免费个人测试）
1. 在 Windows 安装 iTunes（非 Microsoft Store 版）与 Sideloadly。
2. 数据线连接 iPhone 并信任此电脑。
3. 把 `VoiceTranslator-unsigned.ipa` 拖进 Sideloadly，填写你的 Apple ID 并点击 Start 安装。
4. 安装后在 iPhone「设置 → 通用 → VPN 与设备管理」信任开发者证书。

> 重要提示：免费 Apple ID 签名有效期为 7 天，且可能限制 **App Group（主 APP 与键盘共享数据）**。如需完整启用 App Group 与长期稳定运行，建议使用付费 Apple 开发者账号（$99/年）签出正式描述文件并上传 TestFlight。

### 方式 B：真机启用键盘步骤
1. 打开「声译键盘」主 APP，授权「麦克风」与「语音识别」。
2. 前往 iPhone「设置 → 通用 → 键盘 → 键盘 → 添加新键盘」选择「声译键盘」。
3. 点击已添加的「声译键盘」，开启 **「允许完全访问」**。
4. 打开 WhatsApp / Telegram / 微信 / TikTok 私信，切换至「声译键盘」开始测试。

## 阻断修复后验收标准

- [ ] 真机「设置 → 通用 → 键盘 → 键盘」能稳定看到并添加「声译键盘」，重启手机后仍保留。
- [ ] 在至少 2 款聊天软件（如 WhatsApp + 微信）中连续切换键盘 20 次无闪退、无白屏、无卡死。
- [ ] 开启/关闭「允许完全访问」均有准确状态反馈；关闭时触发跳转主 APP 录音兜底而非静默失败。
- [ ] 20 句准确性回归测试（含否定、时态、人称、数字单位、多轮省略）无漏译、无否定反转、无数字丢失。
- [ ] 断网、飞行模式、无声录音、接口报错时明确显示错误原因并提供重试/复制/手动输入，零假成功。
