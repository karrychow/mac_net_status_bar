import SwiftUI

// Icon picker component
struct IconPicker: View {
    @Binding var selectedIcon: String
    @Environment(\.dismiss) var dismiss

    // Predefined icon options organized by category
    let iconCategories: [(String, [IconOption])] = [
        ("网络", [
            IconOption(name: "network", symbol: "network"),
            IconOption(name: "WiFi", symbol: "wifi"),
            IconOption(name: "天线", symbol: "antenna.radiowaves.left.and.right"),
            IconOption(name: "全球", symbol: "globe"),
            IconOption(name: "服务器", symbol: "server.rack")
        ]),
        ("社交", [
            IconOption(name: "人物", symbol: "person.3.fill"),
            IconOption(name: "消息", symbol: "message.fill"),
            IconOption(name: "聊天", symbol: "bubble.left.and.bubble.right.fill"),
            IconOption(name: "分享", symbol: "square.and.arrow.up.fill"),
            IconOption(name: "心形", symbol: "heart.fill")
        ]),
        ("工具", [
            IconOption(name: "锤子", symbol: "hammer.circle.fill"),
            IconOption(name: "扳手", symbol: "wrench.and.screwdriver.fill"),
            IconOption(name: "齿轮", symbol: "gearshape.fill"),
            IconOption(name: "代码", symbol: "chevron.left.forwardslash.chevron.right"),
            IconOption(name: "终端", symbol: "terminal.fill")
        ]),
        ("媒体", [
            IconOption(name: "播放", symbol: "play.circle.fill"),
            IconOption(name: "视频", symbol: "video.fill"),
            IconOption(name: "音乐", symbol: "music.note"),
            IconOption(name: "相机", symbol: "camera.fill"),
            IconOption(name: "图片", symbol: "photo.fill")
        ]),
        ("搜索", [
            IconOption(name: "放大镜", symbol: "magnifyingglass.circle.fill"),
            IconOption(name: "搜索", symbol: "magnifyingglass"),
            IconOption(name: "指南针", symbol: "safari.fill"),
            IconOption(name: "书签", symbol: "book.fill"),
            IconOption(name: "文档", symbol: "doc.fill")
        ]),
        ("符号", [
            IconOption(name: "星星", symbol: "star.fill"),
            IconOption(name: "旗帜", symbol: "flag.fill"),
            IconOption(name: "标签", symbol: "tag.fill"),
            IconOption(name: "位置", symbol: "location.fill"),
            IconOption(name: "时钟", symbol: "clock.fill")
        ]),
        ("状态", [
            IconOption(name: "对勾", symbol: "checkmark.circle.fill"),
            IconOption(name: "叉号", symbol: "xmark.circle.fill"),
            IconOption(name: "感叹号", symbol: "exclamationmark.triangle.fill"),
            IconOption(name: "问号", symbol: "questionmark.circle.fill"),
            IconOption(name: "信息", symbol: "info.circle.fill")
        ]),
        ("箭头", [
            IconOption(name: "上箭头", symbol: "arrow.up.circle.fill"),
            IconOption(name: "下箭头", symbol: "arrow.down.circle.fill"),
            IconOption(name: "刷新", symbol: "arrow.clockwise.circle.fill"),
            IconOption(name: "转发", symbol: "arrow.forward.circle.fill"),
            IconOption(name: "返回", symbol: "arrow.backward.circle.fill")
        ])
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("选择图标")
                    .font(.headline)
                Spacer()
                Button("完成") {
                    dismiss()
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider()

            // Icon grid
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(iconCategories, id: \.0) { category, icons in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(category)
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                            LazyVGrid(columns: [
                                GridItem(.adaptive(minimum: 60), spacing: 8)
                            ], spacing: 8) {
                                ForEach(icons) { icon in
                                    IconButton(
                                        icon: icon,
                                        isSelected: selectedIcon == icon.symbol,
                                        action: {
                                            selectedIcon = icon.symbol
                                        }
                                    )
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
        }
        .frame(width: 450, height: 550)
    }
}

struct IconOption: Identifiable {
    let id = UUID()
    let name: String
    let symbol: String
}

struct IconButton: View {
    let icon: IconOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon.symbol)
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? .white : .blue)
                    .frame(width: 44, height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(isSelected ? Color.blue : Color.gray.opacity(0.1))
                    )

                Text(icon.name)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
        .buttonStyle(.plain)
    }
}
