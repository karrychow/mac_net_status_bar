import SwiftUI

struct PopoverView: View {
    @ObservedObject var networkMonitor: NetworkMonitor
    @StateObject private var proxyService = ProxyInfoService()

    var body: some View {
        VStack(spacing: 0) {
            // Proxy Information Section
            ProxyInfoSection(proxyService: proxyService)

            Divider()

            // Network Status Section
            ScrollView {
                VStack(spacing: 6) {
                    ForEach(Array(zip(networkMonitor.groups, networkMonitor.groupResults)), id: \.0.id) { group, result in
                        GroupStatusCard(group: group, result: result)
                    }
                }
                .padding(12)
            }

            Divider()

            // Footer with actions
            HStack {
                Button(action: {
                    networkMonitor.checkAllGroups()
                    proxyService.refresh()
                }) {
                    Label("刷新", systemImage: "arrow.clockwise")
                }
                .disabled(networkMonitor.isChecking)

                Spacer()

                if let lastChecked = networkMonitor.groupResults.first?.lastChecked {
                    Text("更新: \(formatTime(lastChecked))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
        }
        .frame(width: 360, height: 500)
        .onAppear {
            proxyService.fetchProxyInfo()
        }
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

struct ProxyInfoSection: View {
    @ObservedObject var proxyService: ProxyInfoService

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "network")
                    .foregroundColor(.blue)
                Text("网络信息")
                    .font(.headline)
                Spacer()
            }

            if proxyService.isLoading {
                ProgressView()
                    .scaleEffect(0.8)
            } else if let error = proxyService.error {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    // 局域网IP
                    if let localIP = proxyService.networkInfo.localIP {
                        InfoRow(label: "局域网", value: localIP)
                    }

                    // 系统代理配置
                    if let proxy = proxyService.networkInfo.systemProxy {
                        InfoRow(label: "系统代理", value: proxy)
                    }

                    Divider()
                        .padding(.vertical, 2)

                    // 外网IP信息
                    if let publicIP = proxyService.networkInfo.publicIP {
                        InfoRow(label: "外网IP", value: publicIP)

                        if let location = proxyService.networkInfo.location {
                            InfoRow(label: "位置", value: location)
                        }

                        if let isp = proxyService.networkInfo.isp {
                            InfoRow(label: "ISP", value: isp)
                        }
                    } else {
                        Text("正在获取外网信息...")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label + ":")
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 40, alignment: .leading)
            Text(value)
                .font(.caption)
                .textSelection(.enabled)
            Spacer()
        }
    }
}

struct GroupStatusCard: View {
    let group: DetectionGroup
    let result: GroupCheckResult
    @State private var isExpanded = true  // 默认展开

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {  // 减小间距
            // Group header
            Button(action: {
                withAnimation {
                    isExpanded.toggle()
                }
            }) {
                HStack(spacing: 6) {  // 减小间距
                    Image(systemName: group.icon)
                        .font(.system(size: 12))  // 更小的图标
                        .foregroundColor(.blue)
                        .frame(width: 14)

                    Text(group.name)
                        .font(.caption)  // 更小的字体

                    Spacer()

                    // Status indicator
                    HStack(spacing: 3) {
                        Text("\(result.accessibleCount)/\(result.totalCount)")
                            .font(.caption2)
                            .foregroundColor(.secondary)

                        Circle()
                            .fill(statusColor(result.overallStatus))
                            .frame(width: 6, height: 6)  // 更小的圆点
                    }

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 8))  // 更小的箭头
                        .foregroundColor(.secondary)
                }
            }
            .buttonStyle(.plain)

            // Expanded URL list
            if isExpanded {
                VStack(alignment: .leading, spacing: 2) {  // 更小的间距
                    ForEach(result.urlResults) { urlResult in
                        URLStatusRow(result: urlResult)
                    }
                }
                .padding(.leading, 20)  // 减小缩进
            }
        }
        .padding(8)  // 减小内边距
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(4)  // 更小的圆角
    }

    private func statusColor(_ status: URLStatus) -> Color {
        switch status {
        case .accessible: return .green
        case .blocked: return .red
        case .timeout: return .orange
        case .error: return .gray
        case .checking: return .blue
        }
    }
}

struct URLStatusRow: View {
    let result: URLCheckResult

    var body: some View {
        Button(action: {
            if let url = URL(string: result.url) {
                NSWorkspace.shared.open(url)
            }
        }) {
            HStack {
                Circle()
                    .fill(statusColor)
                    .frame(width: 6, height: 6)

                Text(displayURL)
                    .font(.caption)
                    .lineLimit(1)
                    .underline()
                    .foregroundColor(.blue)

                Spacer()

                Text(result.status.displayName)
                    .font(.caption2)
                    .foregroundColor(.secondary)

                if let responseTime = result.responseTime {
                    Text(String(format: "%.0fms", responseTime * 1000))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var displayURL: String {
        result.url
            .replacingOccurrences(of: "https://", with: "")
            .replacingOccurrences(of: "http://", with: "")
            .replacingOccurrences(of: "www.", with: "")
    }

    private var statusColor: Color {
        switch result.status {
        case .accessible: return .green
        case .blocked: return .red
        case .timeout: return .orange
        case .error: return .gray
        case .checking: return .blue
        }
    }
}
