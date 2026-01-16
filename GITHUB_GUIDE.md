# GitHub 上传指南

## 📋 准备工作

项目已经清理完毕，可以上传到 GitHub 了！

## 🚀 上传步骤

### 1. 初始化 Git 仓库（如果还没有）

```bash
cd /Users/yangchenghao1/Desktop/TypeSmart
git init
```

### 2. 添加所有文件

```bash
git add .
```

### 3. 提交

```bash
git commit -m "Initial commit: TypeSmart v1.0.0

✨ Features:
- Push-to-talk voice input with Fn key
- Local speech recognition using Apple Speech Framework
- LLM-powered text refinement
- Liquid glass style UI
- Native macOS performance

📦 Includes:
- Source code
- Build scripts
- DMG packaging script
- Complete documentation
"
```

### 4. 在 GitHub 上创建仓库

1. 访问 https://github.com/new
2. 仓库名: `TypeSmart`
3. 描述: `智能语音输入助手 for macOS - 长按 Fn 键说话，松开自动转换为文字`
4. 选择 Public 或 Private
5. **不要**勾选 "Initialize this repository with a README"
6. 点击 "Create repository"

### 5. 关联远程仓库

```bash
git remote add origin https://github.com/你的用户名/TypeSmart.git
```

### 6. 推送到 GitHub

```bash
git branch -M main
git push -u origin main
```

---

## 📦 发布 Release

### 1. 创建 Tag

```bash
git tag -a v1.0.0 -m "Release v1.0.0"
git push origin v1.0.0
```

### 2. 在 GitHub 上创建 Release

1. 访问你的仓库页面
2. 点击 "Releases" → "Create a new release"
3. 选择 tag: `v1.0.0`
4. Release title: `TypeSmart v1.0.0`
5. 描述:
```markdown
## ✨ 首个正式版本

TypeSmart 是一款智能语音输入助手，专为 macOS 设计。

### 主要特性
- 🎙️ 对讲机模式 - 长按 Fn 键说话，松开停止
- 🧠 本地语音识别 - 使用 Apple Speech Framework
- ✍️ LLM 智能优化 - 自动去除停顿词，添加标点
- 🎨 液态玻璃风格 UI
- 🚀 原生性能

### 安装方法
下载 `TypeSmart-1.0.0.dmg`，双击挂载，拖动到 Applications 文件夹即可。

### 系统要求
- macOS 13.0 或更高版本
```

6. 上传 `dist/TypeSmart-1.0.0.dmg` 作为附件
7. 点击 "Publish release"

---

## 📝 项目文件说明

### 核心文件
- `README.md` - 项目说明
- `LICENSE` - MIT 许可证
- `CHANGELOG.md` - 更新日志
- `.gitignore` - Git 忽略规则

### 源代码
- `TypeSmart/Sources/` - Swift 源代码
- `TypeSmart/Info.plist` - 应用配置

### 脚本
- `build.sh` - 编译脚本
- `package.sh` - 打包 DMG 脚本

### 资源
- `icon.png` - 应用图标源文件
- `icon.iconset/` - 各尺寸图标文件（自动生成）

---

## 🎯 后续维护

### 更新代码

```bash
git add .
git commit -m "描述你的更改"
git push
```

### 发布新版本

1. 更新 `CHANGELOG.md`
2. 修改 `package.sh` 中的版本号（第75行 `DMG_NAME`）
3. 重新打包:
   ```bash
   ./package.sh
   ```
4. DMG 图标会自动设置（通过脚本中的 sips/DeRez/Rez 命令）
5. 创建新的 tag 和 release:
   ```bash
   git tag -a v1.0.1 -m "Release v1.0.1"
   git push origin v1.0.1
   ```

---

## ✅ 检查清单

- [x] 删除不需要的文件
- [x] 优化项目结构
- [x] 创建 README.md
- [x] 创建 LICENSE
- [x] 创建 CHANGELOG.md
- [x] 创建 .gitignore
- [ ] 初始化 Git 仓库
- [ ] 提交代码
- [ ] 推送到 GitHub
- [ ] 创建 Release
- [ ] 上传 DMG 文件

---

现在你可以按照上面的步骤上传到 GitHub 了！🚀
