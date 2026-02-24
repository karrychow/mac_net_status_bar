# 图标选择器功能说明

## 功能概述

新增的可视化图标选择器让用户可以通过点击的方式选择分组图标，无需记忆或输入 SF Symbol 名称。

## 使用方法

### 1. 打开图标选择器
- 在设置界面中，点击"添加分组"或"编辑分组"
- 在"基本信息"部分，点击"选择图标"按钮
- 图标选择器弹窗将会打开

### 2. 浏览图标
图标按以下 8 个分类组织：

#### 网络类
- network (网络)
- wifi (WiFi)
- antenna.radiowaves.left.and.right (天线)
- globe (全球)
- server.rack (服务器)

#### 社交类
- person.3.fill (人物)
- message.fill (消息)
- bubble.left.and.bubble.right.fill (聊天)
- square.and.arrow.up.fill (分享)
- heart.fill (心形)

#### 工具类
- hammer.circle.fill (锤子)
- wrench.and.screwdriver.fill (扳手)
- gearshape.fill (齿轮)
- chevron.left.forwardslash.chevron.right (代码)
- terminal.fill (终端)

#### 媒体类
- play.circle.fill (播放)
- video.fill (视频)
- music.note (音乐)
- camera.fill (相机)
- photo.fill (图片)

#### 搜索类
- magnifyingglass.circle.fill (放大镜)
- magnifyingglass (搜索)
- safari.fill (指南针)
- book.fill (书签)
- doc.fill (文档)

#### 符号类
- star.fill (星星)
- flag.fill (旗帜)
- tag.fill (标签)
- location.fill (位置)
- clock.fill (时钟)

#### 状态类
- checkmark.circle.fill (对勾)
- xmark.circle.fill (叉号)
- exclamationmark.triangle.fill (感叹号)
- questionmark.circle.fill (问号)
- info.circle.fill (信息)

#### 箭头类
- arrow.up.circle.fill (上箭头)
- arrow.down.circle.fill (下箭头)
- arrow.clockwise.circle.fill (刷新)
- arrow.forward.circle.fill (转发)
- arrow.backward.circle.fill (返回)

### 3. 选择图标
- 点击任意图标即可选中
- 选中的图标会以蓝色背景高亮显示
- 可以随时更换选择

### 4. 完成选择
- 点击"完成"按钮关闭选择器
- 选中的图标会自动应用到分组设置中

## 技术实现

### 组件结构

```swift
IconPicker
├── 分类列表 (8个分类)
│   ├── 网络
│   ├── 社交
│   ├── 工具
│   ├── 媒体
│   ├── 搜索
│   ├── 符号
│   ├── 状态
│   └── 箭头
└── 网格布局 (LazyVGrid)
    └── 图标按钮 (IconButton)
```

### 数据模型

```swift
struct IconOption: Identifiable {
    let id: UUID
    let name: String      // 中文名称
    let symbol: String    // SF Symbol 名称
}
```

### 界面特点

1. **响应式网格**: 使用 `LazyVGrid` 自适应布局
2. **分类组织**: 8 个分类，每个分类 5 个图标
3. **视觉反馈**: 选中状态用蓝色背景标识
4. **中文标签**: 每个图标都有中文名称说明

## 优势

### 用户体验
- ✅ 无需记忆 SF Symbol 名称
- ✅ 可视化选择，所见即所得
- ✅ 分类清晰，快速定位
- ✅ 中文标签，易于理解

### 开发维护
- ✅ 预设常用图标，减少错误
- ✅ 统一视觉风格
- ✅ 易于扩展新图标

## 扩展方法

如需添加更多图标，编辑 `IconPicker.swift` 中的 `iconCategories` 数组：

```swift
let iconCategories: [(String, [IconOption])] = [
    ("新分类", [
        IconOption(name: "图标名", symbol: "sf.symbol.name"),
        // 添加更多图标...
    ]),
    // 现有分类...
]
```

## 截图说明

图标选择器界面包含：
- 顶部标题栏："选择图标" + "完成"按钮
- 滚动区域：显示所有分类和图标
- 网格布局：每行自适应显示图标
- 图标卡片：图标 + 中文名称

## 与设置界面集成

在 `GroupEditView` 中：
1. 添加 `@State private var showIconPicker = false`
2. 图标显示区域改为按钮触发
3. 使用 `.sheet` 模态显示选择器
4. 通过 `@Binding` 双向绑定选中的图标

```swift
Button("选择图标") {
    showIconPicker = true
}
.sheet(isPresented: $showIconPicker) {
    IconPicker(selectedIcon: $icon)
}
```
