import Foundation
import SystemConfiguration
import Network

// 网络信息模型
struct NetworkInfo {
    var localIP: String?           // 局域网IP
    var systemProxy: String?       // 系统代理配置
    var publicIP: String?          // 外网IP
    var location: String?          // 地理位置
    var isp: String?              // ISP信息
    var city: String?
    var region: String?
    var country: String?
}

// ipinfo.io 响应模型
struct IPInfoResponse: Codable {
    let ip: String
    let city: String?
    let region: String?
    let country: String?
    let loc: String?
    let org: String?
    let timezone: String?
}

class ProxyInfoService: ObservableObject {
    @Published var networkInfo = NetworkInfo()
    @Published var isLoading = false
    @Published var error: String?

    private var lastFetchTime: Date?
    private let cacheExpiration: TimeInterval = 300 // 5 minutes

    // 代理信息的便捷访问
    var proxyInfo: IPInfoResponse? {
        if let ip = networkInfo.publicIP,
           let city = networkInfo.city,
           let region = networkInfo.region,
           let country = networkInfo.country,
           let isp = networkInfo.isp {
            return IPInfoResponse(
                ip: ip,
                city: city,
                region: region,
                country: country,
                loc: nil,
                org: isp,
                timezone: nil
            )
        }
        return nil
    }

    init() {
        fetchAllNetworkInfo()
    }

    func fetchAllNetworkInfo() {
        // 检查缓存
        if let lastFetch = lastFetchTime,
           Date().timeIntervalSince(lastFetch) < cacheExpiration,
           networkInfo.publicIP != nil {
            return
        }

        isLoading = true
        error = nil

        // 获取局域网IP
        networkInfo.localIP = getLocalIP()

        // 获取系统代理配置
        networkInfo.systemProxy = getSystemProxy()

        // 获取外网IP和详细信息
        fetchPublicIPInfo()
    }

    func refresh() {
        lastFetchTime = nil
        fetchAllNetworkInfo()
    }

    // 获取局域网IP地址
    private func getLocalIP() -> String? {
        var address: String?
        var ifaddr: UnsafeMutablePointer<ifaddrs>?

        guard getifaddrs(&ifaddr) == 0 else { return nil }
        defer { freeifaddrs(ifaddr) }

        var ptr = ifaddr
        while ptr != nil {
            defer { ptr = ptr?.pointee.ifa_next }

            guard let interface = ptr?.pointee else { continue }
            let addrFamily = interface.ifa_addr.pointee.sa_family

            if addrFamily == UInt8(AF_INET) || addrFamily == UInt8(AF_INET6) {
                let name = String(cString: interface.ifa_name)

                // 只获取 en0 (WiFi) 或 en1 (以太网) 的地址
                if name == "en0" || name == "en1" {
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    getnameinfo(interface.ifa_addr,
                               socklen_t(interface.ifa_addr.pointee.sa_len),
                               &hostname,
                               socklen_t(hostname.count),
                               nil,
                               socklen_t(0),
                               NI_NUMERICHOST)

                    let addr = String(cString: hostname)
                    // 优先返回 IPv4 地址
                    if addrFamily == UInt8(AF_INET) {
                        return addr
                    }
                    if address == nil {
                        address = addr
                    }
                }
            }
        }

        return address
    }

    // 获取系统代理配置和VPN状态
    private func getSystemProxy() -> String? {
        var statusParts: [String] = []

        // 1. 检测VPN连接
        let vpnStatus = checkVPNConnection()
        if !vpnStatus.isEmpty {
            statusParts.append(vpnStatus)
        }

        // 2. 检测系统代理配置
        guard let proxySettings = CFNetworkCopySystemProxySettings()?.takeRetainedValue() as? [String: Any] else {
            return statusParts.isEmpty ? "无代理" : statusParts.joined(separator: " | ")
        }

        var proxyInfo: [String] = []

        // HTTP 代理
        if let httpEnable = proxySettings["HTTPEnable"] as? Int, httpEnable == 1,
           let httpHost = proxySettings["HTTPProxy"] as? String,
           let httpPort = proxySettings["HTTPPort"] as? Int {
            proxyInfo.append("HTTP:\(httpHost):\(httpPort)")
        }

        // HTTPS 代理
        if let httpsEnable = proxySettings["HTTPSEnable"] as? Int, httpsEnable == 1,
           let httpsHost = proxySettings["HTTPSProxy"] as? String,
           let httpsPort = proxySettings["HTTPSPort"] as? Int {
            proxyInfo.append("HTTPS:\(httpsHost):\(httpsPort)")
        }

        // SOCKS 代理
        if let socksEnable = proxySettings["SOCKSEnable"] as? Int, socksEnable == 1,
           let socksHost = proxySettings["SOCKSProxy"] as? String,
           let socksPort = proxySettings["SOCKSPort"] as? Int {
            proxyInfo.append("SOCKS:\(socksHost):\(socksPort)")
        }

        if !proxyInfo.isEmpty {
            statusParts.append(proxyInfo.joined(separator: ", "))
        }

        return statusParts.isEmpty ? "无代理" : statusParts.joined(separator: " | ")
    }

    // 检测VPN连接状态
    private func checkVPNConnection() -> String {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0 else { return "" }
        defer { freeifaddrs(ifaddr) }

        var vpnInterfaces: [String] = []
        var ptr = ifaddr

        while ptr != nil {
            defer { ptr = ptr?.pointee.ifa_next }

            guard let interface = ptr?.pointee else { continue }
            let name = String(cString: interface.ifa_name)

            // 检测常见的VPN接口
            // utun: IPSec, IKEv2, OpenVPN
            // ppp: L2TP, PPTP
            // ipsec: IPSec
            // tun, tap: OpenVPN
            if name.hasPrefix("utun") || name.hasPrefix("ppp") ||
               name.hasPrefix("ipsec") || name.hasPrefix("tun") ||
               name.hasPrefix("tap") {
                if !vpnInterfaces.contains(name) {
                    vpnInterfaces.append(name)
                }
            }
        }

        if !vpnInterfaces.isEmpty {
            return "VPN已连接(\(vpnInterfaces.joined(separator: ", ")))"
        }

        return ""
    }

    // 获取外网IP和详细信息
    private func fetchPublicIPInfo() {
        guard let url = URL(string: "https://ipinfo.io/json") else {
            error = "Invalid URL"
            isLoading = false
            return
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 10

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false

                if let error = error {
                    self?.error = "网络错误: \(error.localizedDescription)"
                    return
                }

                guard let data = data else {
                    self?.error = "无数据返回"
                    return
                }

                do {
                    let decoder = JSONDecoder()
                    let info = try decoder.decode(IPInfoResponse.self, from: data)

                    self?.networkInfo.publicIP = info.ip
                    self?.networkInfo.city = info.city
                    self?.networkInfo.region = info.region
                    self?.networkInfo.country = info.country
                    self?.networkInfo.isp = info.org

                    if let city = info.city, let region = info.region, let country = info.country {
                        self?.networkInfo.location = "\(city), \(region), \(country)"
                    }

                    self?.lastFetchTime = Date()
                } catch {
                    self?.error = "解析失败: \(error.localizedDescription)"
                }
            }
        }.resume()
    }

    // 便捷方法：获取外网IP信息
    func fetchProxyInfo() {
        fetchAllNetworkInfo()
    }
}
