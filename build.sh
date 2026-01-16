#!/bin/bash
# TypeSmart Swift 版本编译脚本

set -e

echo "🚀 开始编译 TypeSmart Swift 版本..."
echo ""

# 进入项目目录
cd "$(dirname "$0")"

# 编译所有 Swift 文件
echo "📦 编译 Swift 代码..."
swiftc \
    -o TypeSmartApp \
    -framework SwiftUI \
    -framework AppKit \
    -framework AVFoundation \
    -framework Speech \
    -framework Carbon \
    Sources/*.swift

if [ $? -eq 0 ]; then
    echo "✅ 编译成功!"
    echo ""
    echo "📍 可执行文件: $(pwd)/TypeSmartApp"
    echo ""
    echo "🎉 运行方法:"
    echo "   ./TypeSmartApp"
    echo ""
else
    echo "❌ 编译失败"
    exit 1
fi
