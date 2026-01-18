#!/bin/bash
# TypeSmart 打包脚本 - 创建 .app 和 .dmg（简化版）

set -e

echo "🚀 开始打包 TypeSmart..."
echo ""

# 1. 编译
echo "📦 编译应用..."
./build.sh

# 2. 创建 .app 包结构
echo ""
echo "📁 创建 .app 包结构..."

APP_NAME="TypeSmart.app"
APP_DIR="dist/$APP_NAME"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

# 清理旧的
rm -rf dist
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

# 3. 复制可执行文件
echo "📋 复制可执行文件..."
cp TypeSmartApp "$MACOS_DIR/TypeSmart"
chmod +x "$MACOS_DIR/TypeSmart"

# 4. 复制 Info.plist
echo "📝 复制 Info.plist..."
cp Info.plist "$CONTENTS_DIR/Info.plist"

# 5. 创建并复制图标
if [ -f "icon.png" ]; then
    echo "🎨 创建应用图标..."
    
    # 创建 iconset
    mkdir -p icon.iconset
    sips -z 16 16     icon.png --out icon.iconset/icon_16x16.png > /dev/null 2>&1
    sips -z 32 32     icon.png --out icon.iconset/icon_16x16@2x.png > /dev/null 2>&1
    sips -z 32 32     icon.png --out icon.iconset/icon_32x32.png > /dev/null 2>&1
    sips -z 64 64     icon.png --out icon.iconset/icon_32x32@2x.png > /dev/null 2>&1
    sips -z 128 128   icon.png --out icon.iconset/icon_128x128.png > /dev/null 2>&1
    sips -z 256 256   icon.png --out icon.iconset/icon_128x128@2x.png > /dev/null 2>&1
    sips -z 256 256   icon.png --out icon.iconset/icon_256x256.png > /dev/null 2>&1
    sips -z 512 512   icon.png --out icon.iconset/icon_256x256@2x.png > /dev/null 2>&1
    sips -z 512 512   icon.png --out icon.iconset/icon_512x512.png > /dev/null 2>&1
    sips -z 1024 1024 icon.png --out icon.iconset/icon_512x512@2x.png > /dev/null 2>&1
    
    # 转换为 .icns
    iconutil -c icns icon.iconset -o "$RESOURCES_DIR/AppIcon.icns" 2>/dev/null || {
        echo "   ⚠️  iconutil 失败，尝试直接复制 PNG..."
        cp icon.png "$RESOURCES_DIR/AppIcon.png"
    }
    
    # 清理临时文件
    # rm -rf icon.iconset
fi


# 6. 创建 PkgInfo
echo "APPL????" > "$CONTENTS_DIR/PkgInfo"

echo ""
echo "✅ .app 包创建完成: $APP_DIR"
echo ""

# 7. 创建 DMG
echo "💿 创建 DMG 文件..."

DMG_NAME="TypeSmart-1.0.1.dmg"
DMG_TEMP="dist/dmg_temp"
DMG_FINAL="dist/$DMG_NAME"

# 创建临时目录
mkdir -p "$DMG_TEMP"

# 复制 .app 到临时目录
cp -R "$APP_DIR" "$DMG_TEMP/"

# 创建 Applications 快捷方式
ln -s /Applications "$DMG_TEMP/Applications"

# 创建安装说明
cat > "$DMG_TEMP/安装说明.txt" << 'EOF'
📦 TypeSmart 安装方法

1. 将 TypeSmart.app 拖到 Applications 文件夹
2. 在 Launchpad 中找到并启动 TypeSmart
3. 首次使用需要授予麦克风和语音识别权限

使用方法:
- 长按 Fn 键开始说话
- 松开 Fn 键停止录音
- 等待 2-3 秒，文本自动输入

更多信息: https://github.com/ClausYang/TypeSmart
EOF

# 确保有 .icns 文件用于 DMG
if [ ! -f "AppIcon.icns" ] && [ -d "icon.iconset" ]; then
    echo "🎨 生成 DMG 图标..."
    iconutil -c icns icon.iconset -o AppIcon.icns 2>/dev/null || {
        echo "   ⚠️  iconutil 失败"
    }
fi

# 创建 DMG
echo "📦 正在打包 DMG..."
if [ -f "AppIcon.icns" ]; then
    # 方法1: 使用 hdiutil 创建 DMG 并设置图标
    hdiutil create -volname "TypeSmart" \
        -srcfolder "$DMG_TEMP" \
        -ov \
        -format UDZO \
        "$DMG_FINAL"
    
    # 方法2: 使用 sips 和 DeRez/Rez 为 DMG 添加图标
    echo "🎨 为 DMG 添加图标..."
    
    # 创建临时图标资源文件
    TMP_ICNS="/tmp/dmg_icon.icns"
    cp AppIcon.icns "$TMP_ICNS"
    
    # 使用 sips 设置图标 (macOS 10.5+)
    sips -i "$TMP_ICNS" 2>/dev/null || true
    
    # 提取图标资源
    DeRez -only icns "$TMP_ICNS" > /tmp/icns.rsrc 2>/dev/null || true
    
    # 将图标资源附加到 DMG
    Rez -append /tmp/icns.rsrc -o "$DMG_FINAL" 2>/dev/null || true
    
    # 设置自定义图标标志
    SetFile -a C "$DMG_FINAL" 2>/dev/null || {
        echo "   ⚠️  SetFile 未找到，DMG 图标可能不会显示"
        echo "   💡 提示: 可以安装 Xcode Command Line Tools"
    }
    
    # 清理临时文件
    rm -f "$TMP_ICNS" /tmp/icns.rsrc
else
    # 没有图标文件，直接创建 DMG
    hdiutil create -volname "TypeSmart" \
        -srcfolder "$DMG_TEMP" \
        -ov \
        -format UDZO \
        "$DMG_FINAL"
fi

# 清理临时文件
rm -rf "$DMG_TEMP"

echo ""
echo "🎉 打包完成!"
echo ""
echo "📍 文件位置:"
echo "   .app: $(pwd)/$APP_DIR"
echo "   .dmg: $(pwd)/$DMG_FINAL"
echo ""
echo "💡 使用方法:"
echo "   1. 双击 $DMG_NAME 挂载镜像"
echo "   2. 将 TypeSmart.app 拖到 Applications 文件夹"
echo "   3. 在 Launchpad 中找到并启动 TypeSmart"
echo ""
echo "📝 说明:"
echo "   DMG 中包含:"
echo "   - TypeSmart.app (应用程序)"
echo "   - Applications (快捷方式)"
echo "   - 安装说明.txt"
echo ""
echo "   这是标准的 macOS 安装方式，用户需要将 app 拖到 Applications。"
echo ""
