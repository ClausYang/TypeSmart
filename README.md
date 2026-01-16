# TypeSmart

<p align="center">
  <img src="icon.png" width="128" height="128" alt="TypeSmart Icon">
</p>

<p align="center">
  <strong>智能语音输入助手 for macOS</strong>
</p>

<p align="center">
  长按 Fn 键说话，松开自动转换为文字 | 本地语音识别 | LLM 智能优化
</p>

---

## ✨ 特性

- 🎙️ **对讲机模式** - 长按 Fn 键说话，松开停止
- 🧠 **本地语音识别** - 使用 Apple Speech Framework，无需联网
- ✍️ **LLM 智能优化** - 自动去除停顿词，添加标点，保持原意
- 🎨 **液态玻璃 UI** - 精致的进度条，实时显示录音和处理状态
- 🚀 **原生性能** - Swift 编写，轻量高效
- 🔒 **隐私优先** - 语音识别在本地完成

---

## 📥 安装

### 方式 1: 下载 DMG（推荐）

1. 下载 [TypeSmart-1.0.0.dmg](https://github.com/ClausYang/TypeSmart/releases)
2. 双击挂载镜像
3. 拖动 `TypeSmart.app` 到 `Applications` 文件夹
4. 在 Launchpad 中启动 TypeSmart

### 方式 2: 从源码编译

```bash
git clone https://github.com/ClausYang/TypeSmart.git
cd TypeSmart
./build.sh
./TypeSmartApp
```

---

## 🚀 使用方法

### 1. 首次配置

启动后，点击菜单栏 🎙️ 图标 → **设置**，配置 LLM API：

- **API Key**: 你的 LLM API Key
- **Base URL**: 如 `https://api.deepseek.com/chat/completions`
- **Model Name**: 如 `deepseek-chat`

### 2. 开始使用

1. **长按 Fn 键** 开始说话
   - 🔴 菜单栏图标变红
   - 📊 屏幕底部出现绿色音量条
   
2. **说话** (5-30 秒为佳)

3. **松开 Fn 键** 停止录音
   - 🔵 音量条变为蓝色进度条
   - 💭 显示 "Thinking..."
   
4. **等待 2-3 秒**，文本自动输入到光标位置

### 3. 授予权限

首次使用需要授予以下权限：

- ✅ **麦克风** - 用于录制语音
- ✅ **语音识别** - 用于转换语音为文字
- ✅ **辅助功能** - 用于自动输入文本

在 **系统设置 → 隐私与安全性** 中授予。

---

## 🎯 工作原理

```
长按 Fn 键
    ↓
录制音频 (显示音量条)
    ↓
松开 Fn 键
    ↓
Apple Speech 识别 (本地)
    ↓
LLM 优化文本 (去除停顿词、添加标点)
    ↓
自动输入到光标位置
```

---

## 🛠️ 技术栈

- **语言**: Swift
- **UI**: AppKit (液态玻璃风格)
- **语音识别**: Apple Speech Framework
- **音频**: AVFoundation
- **快捷键**: Carbon API
- **LLM**: OpenAI 兼容 API

---

## 📋 系统要求

- macOS 13.0 或更高版本
- 麦克风
- 网络连接（用于 LLM 优化）

---

## 🔧 开发

### 项目结构

```
TypeSmart/
├── Sources/               # Swift 源代码
│   ├── TypeSmartApp.swift
│   ├── AppDelegate.swift
│   ├── HotkeyManager.swift
│   ├── AudioRecorder.swift
│   ├── SpeechRecognizer.swift
│   ├── LLMService.swift
│   ├── TextInputService.swift
│   ├── AppSettings.swift
│   ├── SettingsView.swift
│   └── VolumeWindow.swift
├── Resources/             # 资源文件
├── Info.plist             # 应用配置
├── build.sh               # 编译脚本
├── package.sh             # 打包脚本
├── icon.png               # 应用图标
└── README.md
```

### 编译

```bash
./build.sh
```

### 打包 DMG

```bash
./package.sh
```

生成的文件在 `dist/` 目录：
- `TypeSmart.app` - 应用包
- `TypeSmart-1.0.0.dmg` - 安装镜像

---

## 🎨 自定义

### 修改快捷键

编辑 `TypeSmart/Sources/HotkeyManager.swift`，修改监听的键：

```swift
// 当前: Fn 键
let isFnPressed = flags.contains(.maskSecondaryFn)

// 改为其他键，例如右 Command:
let isRightCommandPressed = flags.contains(.maskCommand)
```

### 修改 LLM Prompt

编辑 `TypeSmart/Sources/LLMService.swift`，修改 `systemPrompt`。

---

## 🐛 故障排除

### Q: 长按 Fn 键没反应？

**A**: 确保已授予辅助功能权限：
1. 系统设置 → 隐私与安全性 → 辅助功能
2. 添加 `Terminal` 或 `TypeSmart.app`
3. 重启应用

### Q: 无法输入文本？

**A**: 需要辅助功能权限才能自动输入文本。

### Q: 语音识别不准确？

**A**: 
- 确保环境安静
- 说话清晰
- 使用外置麦克风效果更好

### Q: LLM 改变了我的原意？

**A**: 在设置中调整 LLM 的 System Prompt，或者不使用 LLM（直接输出语音识别结果）。

---

## 📄 许可证

MIT License

---

## 🙏 致谢

- Apple Speech Framework - 本地语音识别
- OpenAI - LLM API 标准

---

## 📮 联系

- GitHub Issues: [提交问题](https://github.com/ClausYang/TypeSmart/issues)
- Email: yangchenghao1996@gmail.com

---

<p align="center">
  Made with ❤️ for macOS
</p>
