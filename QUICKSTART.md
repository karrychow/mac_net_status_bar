# 快速开始指南

## 快速启动

### 方式一：使用启动脚本（推荐）
```bash
./scripts/start.sh
```

### 方式二：直接运行
```bash
swift run
```

### 方式三：运行可执行文件
```bash
swift build
.build/debug/NetworkStatusBar
```

## 停止应用
```bash
./scripts/stop.sh
```

## 构建发布版本
```bash
./scripts/build-release.sh
```

## 常用命令

### 查看应用状态
```bash
ps aux | grep NetworkStatusBar | grep -v grep
```

### 清理构建缓存
```bash
swift package clean
```

### 重新构建
```bash
swift build --clean
swift build
```

## 首次使用

1. **启动应用**
   ```bash
   ./scripts/start.sh
   ```

2. **查看菜单栏**
   - 应用启动后会在菜单栏显示网络图标
   - 图标颜色表示网络状态

3. **点击图标**
   - 查看详细的网络检测结果
   - 查看当前代理信息

4. **配置设置**
   - 点击"设置"按钮
   - 添加自定义检测分组
   - 设置自动刷新间隔

## 故障排查

### 应用无法启动
```bash
# 检查是否已经在运行
./scripts/stop.sh
# 重新启动
./scripts/start.sh
```

### 构建失败
```bash
# 清理并重新构建
swift package clean
swift build
```

### 菜单栏图标不显示
- 检查系统偏好设置 > 控制中心 > 菜单栏
- 确保应用进程正在运行

## 开发调试

### 查看日志
应用使用标准输出，可以通过以下方式查看：
```bash
swift run 2>&1 | tee app.log
```

### 修改代码后重启
```bash
./scripts/stop.sh
./scripts/start.sh
```

## 更多信息

详细功能说明请查看 [README.md](README.md)
