import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()

    private init() {
        requestAuthorization()
    }

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            if granted {
                print("通知权限已授予")
            } else if let error = error {
                print("通知权限请求失败: \(error.localizedDescription)")
            }
        }
    }

    func sendNetworkStatusNotification(status: OverallStatus, details: String) {
        let content = UNMutableNotificationContent()
        content.title = "网络状态变化"

        switch status {
        case .allAccessible:
            content.body = "✅ 所有网站都可访问"
            content.sound = .default
        case .partiallyAccessible:
            content.body = "⚠️ 部分网站可访问\n\(details)"
            content.sound = .default
        case .blocked:
            content.body = "❌ 网络访问受限\n\(details)"
            content.sound = .defaultCritical
        case .unknown:
            content.body = "❓ 网络状态未知"
            content.sound = nil
        }

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("发送通知失败: \(error.localizedDescription)")
            }
        }
    }

    func sendProxyChangeNotification(newIP: String, location: String) {
        let content = UNMutableNotificationContent()
        content.title = "代理信息变化"
        content.body = "🌐 新 IP: \(newIP)\n📍 位置: \(location)"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("发送通知失败: \(error.localizedDescription)")
            }
        }
    }
}
