# Network Status Bar - macOS 网络状态栏工具

一个用于监控网络访问状态的 macOS 菜单栏应用，特别适用于检测在受限网络环境下对特定网站的访问情况。

## 功能特性

- ✅ **状态栏图标**: 实时显示网络状态（绿色/黄色/红色）
- 🌐 **代理信息**: 通过 ipinfo.io 显示当前 IP、位置和 ISP 信息
- 📊 **分组检测**: 预置多个检测分组（社交媒体、搜索引擎、开发工具、流媒体）
- ⚙️ **自定义配置**: 可添加、编辑和删除检测分组
- 🎨 **图标选择器**: 可视化选择分组图标，无需输入名称
- 🔄 **自动刷新**: 支持设置自动刷新间隔（1/5/15/30 分钟）
- 💾 **持久化存储**: 自动保存用户配置

## 预置检测分组

### 社交媒体
- Facebook
- X (Twitter)
- Instagram

### 搜索 & AI
- Google
- ChatGPT (OpenAI)
- Bing

### 开发工具
- GitHub
- Stack Overflow
- GitLab

### 流媒体
- YouTube
- Netflix
- Twitch

## 构建和运行

### 构建应用
```bash
swift build
```

### 运行应用
```bash
swift run
```

### 构建发布版本
```bash
swift build -c release
```

构建完成后，可执行文件位于：
```
.build/release/NetworkStatusBar
```

## 使用说明

1. **启动应用**: 运行后会在菜单栏显示网络图标
2. **查看状态**: 点击图标展开弹窗，查看详细的网络检测结果
3. **刷新数据**: 点击"刷新"按钮手动更新检测结果
4. **配置设置**: 点击"设置"按钮进入设置界面
5. **添加分组**: 在设置中可以添加自定义检测分组
6. **编辑分组**: 点击分组旁的编辑按钮修改名称和网址
7. **自动刷新**: 在设置中配置自动刷新间隔

## 状态说明

- 🟢 **绿色**: 所有网站都可访问
- 🟡 **黄色**: 部分网站可访问
- 🔴 **红色**: 所有网站都无法访问
- ⚪ **灰色**: 未知状态

## 技术栈

- **语言**: Swift 6.2
- **框架**: SwiftUI, Cocoa
- **最低系统**: macOS 13.0+
- **构建工具**: Swift Package Manager

## 项目结构

```
Sources/
├── main.swift              # 应用入口
├── AppDelegate.swift       # 应用委托，管理状态栏
├── Models.swift            # 数据模型
├── NetworkMonitor.swift    # 网络检测服务
├── ProxyInfoService.swift  # 代理信息服务
├── PopoverView.swift       # 弹窗视图
└── SettingsView.swift      # 设置视图
```

## 许可证

MIT License
