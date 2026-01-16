# Changelog

All notable changes to TypeSmart will be documented in this file.

## [1.0.0] - 2026-01-15

### ✨ Features

- 🎙️ 对讲机模式 - 长按 Fn 键说话，松开停止
- 🧠 本地语音识别 - 使用 Apple Speech Framework
- ✍️ LLM 智能优化 - 自动去除停顿词，添加标点
- 🎨 液态玻璃风格 UI - 精致的音量条和进度条
- ⚙️ 可配置的 LLM 设置
- 🔒 隐私优先 - 语音识别在本地完成

### 🎨 UI/UX

- 小巧精致的液态玻璃风格进度条
- 录音时显示绿色音量条
- 处理时显示蓝色进度条 + "Thinking..." 文字
- 菜单栏图标实时状态反馈

### 🛠️ Technical

- Swift + AppKit 实现
- 使用 Apple Speech Framework 进行本地语音识别
- 支持 OpenAI 兼容的 LLM API
- 原生 macOS 性能

### 📦 Distribution

- 提供 .app 应用包
- 提供 .dmg 安装镜像
- 支持从源码编译
