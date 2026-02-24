import Foundation

// Detection group model
struct DetectionGroup: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var icon: String
    var urls: [String]
    var isCustom: Bool

    init(id: UUID = UUID(), name: String, icon: String, urls: [String], isCustom: Bool = false) {
        self.id = id
        self.name = name
        self.icon = icon
        self.urls = urls
        self.isCustom = isCustom
    }

    // Default detection groups
    static let defaults: [DetectionGroup] = [
        DetectionGroup(
            name: "社交媒体",
            icon: "person.3.fill",
            urls: [
                "https://www.facebook.com",
                "https://x.com",
                "https://www.instagram.com",
                "https://telegram.org"
            ]
        ),
        DetectionGroup(
            name: "搜索 & AI",
            icon: "magnifyingglass.circle.fill",
            urls: [
                "https://www.google.com",
                "https://chat.openai.com",
                "https://www.bing.com"
            ]
        ),
        DetectionGroup(
            name: "开发工具",
            icon: "hammer.circle.fill",
            urls: [
                "https://github.com",
                "https://stackoverflow.com",
                "https://gitlab.com"
            ]
        ),
        DetectionGroup(
            name: "流媒体",
            icon: "play.circle.fill",
            urls: [
                "https://www.youtube.com",
                "https://www.netflix.com",
                "https://www.twitch.tv"
            ]
        ),
        DetectionGroup(
            name: "国内常用",
            icon: "globe.asia.australia.fill",
            urls: [
                "https://www.baidu.com",
                "https://www.taobao.com",
                "https://weibo.com",
                "https://www.zhihu.com",
                "https://www.bilibili.com"
            ]
        ),
        DetectionGroup(
            name: "AI 编辑器",
            icon: "terminal.fill",
            urls: [
                "https://cursor.sh",
                "https://github.com/features/copilot",
                "https://codeium.com",
                "https://codeium.com/windsurf",
                "https://v0.dev"
            ]
        )
    ]
}

// URL check result
enum URLStatus: String, Codable {
    case accessible
    case blocked
    case timeout
    case error
    case checking

    var displayName: String {
        switch self {
        case .accessible: return "可访问"
        case .blocked: return "被阻止"
        case .timeout: return "超时"
        case .error: return "错误"
        case .checking: return "检测中"
        }
    }

    var color: String {
        switch self {
        case .accessible: return "green"
        case .blocked: return "red"
        case .timeout: return "orange"
        case .error: return "gray"
        case .checking: return "blue"
        }
    }
}

// Individual URL result
struct URLCheckResult: Identifiable {
    let id = UUID()
    let url: String
    var status: URLStatus
    var responseTime: TimeInterval?

    init(url: String, status: URLStatus = .checking, responseTime: TimeInterval? = nil) {
        self.url = url
        self.status = status
        self.responseTime = responseTime
    }
}

// Group check result
struct GroupCheckResult: Identifiable {
    let id: UUID
    let groupName: String
    var urlResults: [URLCheckResult]
    var lastChecked: Date?

    var overallStatus: URLStatus {
        let statuses = urlResults.map { $0.status }

        if statuses.allSatisfy({ $0 == .accessible }) {
            return .accessible
        } else if statuses.allSatisfy({ $0 == .blocked || $0 == .timeout }) {
            return .blocked
        } else if statuses.contains(.checking) {
            return .checking
        } else {
            return .timeout // Partial access
        }
    }

    var accessibleCount: Int {
        urlResults.filter { $0.status == .accessible }.count
    }

    var totalCount: Int {
        urlResults.count
    }
}

// Overall network status
enum OverallStatus {
    case allAccessible
    case partiallyAccessible
    case blocked
    case unknown
}
