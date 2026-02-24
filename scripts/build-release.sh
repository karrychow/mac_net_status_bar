#!/bin/bash

# Network Status Bar - 发布构建脚本

echo "📦 构建发布版本..."

cd "$(dirname "$0")/.."

# 清理之前的构建
rm -rf .build/release

# 构建发布版本
swift build -c release

if [ $? -eq 0 ]; then
    echo "✅ 发布版本构建成功"
    echo ""
    echo "📍 可执行文件位置："
    echo "   .build/release/NetworkStatusBar"
    echo ""

    # 显示文件大小
    SIZE=$(ls -lh .build/release/NetworkStatusBar | awk '{print $5}')
    echo "📊 文件大小: $SIZE"
    echo ""
    echo "💡 运行发布版本："
    echo "   .build/release/NetworkStatusBar"
else
    echo "❌ 构建失败"
    exit 1
fi
