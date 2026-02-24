#!/bin/bash

# Network Status Bar - 启动脚本

echo "🚀 启动 Network Status Bar..."

# 检查是否已经在运行
if pgrep -f "NetworkStatusBar" > /dev/null; then
    echo "⚠️  应用已经在运行中"
    echo "如需重启，请先运行: ./scripts/stop.sh"
    exit 1
fi

# 构建并运行
cd "$(dirname "$0")/.."

echo "📦 构建应用..."
swift build

if [ $? -eq 0 ]; then
    echo "✅ 构建成功"
    echo "🎯 启动应用..."
    .build/debug/NetworkStatusBar &
    echo "✅ 应用已启动，请查看菜单栏"
    echo ""
    echo "💡 提示："
    echo "   - 点击菜单栏图标查看网络状态"
    echo "   - 使用 ./scripts/stop.sh 停止应用"
    echo "   - 查看 README.md 了解更多功能"
else
    echo "❌ 构建失败"
    exit 1
fi
