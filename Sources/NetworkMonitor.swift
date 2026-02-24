import Foundation
import Combine

class NetworkMonitor: ObservableObject {
    @Published var groups: [DetectionGroup] = []
    @Published var groupResults: [GroupCheckResult] = []
    @Published var isChecking = false
    @Published var overallStatus: OverallStatus = .unknown

    private var timer: Timer?
    private var autoRefreshInterval: TimeInterval = 0 // 0 means disabled

    init() {
        loadGroups()
    }

    func loadGroups() {
        // Load from UserDefaults or use defaults
        if let data = UserDefaults.standard.data(forKey: "detectionGroups"),
           let decoded = try? JSONDecoder().decode([DetectionGroup].self, from: data) {
            groups = decoded
        } else {
            groups = DetectionGroup.defaults
            saveGroups()
        }

        // Initialize results
        groupResults = groups.map { group in
            GroupCheckResult(
                id: group.id,
                groupName: group.name,
                urlResults: group.urls.map { URLCheckResult(url: $0) }
            )
        }
    }

    func saveGroups() {
        if let encoded = try? JSONEncoder().encode(groups) {
            UserDefaults.standard.set(encoded, forKey: "detectionGroups")
        }
    }

    func addGroup(_ group: DetectionGroup) {
        var newGroup = group
        newGroup.isCustom = true
        groups.append(newGroup)
        saveGroups()
        loadGroups()
    }

    func updateGroup(_ group: DetectionGroup) {
        if let index = groups.firstIndex(where: { $0.id == group.id }) {
            groups[index] = group
            saveGroups()
            loadGroups()
        }
    }

    func deleteGroup(_ group: DetectionGroup) {
        groups.removeAll { $0.id == group.id }
        saveGroups()
        loadGroups()
    }

    func resetToDefaults() {
        groups = DetectionGroup.defaults
        saveGroups()
        loadGroups()
    }

    func startMonitoring() {
        checkAllGroups()

        // Load auto-refresh setting
        autoRefreshInterval = UserDefaults.standard.double(forKey: "autoRefreshInterval")
        if autoRefreshInterval > 0 {
            setupTimer()
        }
    }

    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }

    func setAutoRefresh(interval: TimeInterval) {
        autoRefreshInterval = interval
        UserDefaults.standard.set(interval, forKey: "autoRefreshInterval")

        timer?.invalidate()
        timer = nil

        if interval > 0 {
            setupTimer()
        }
    }

    private func setupTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: autoRefreshInterval, repeats: true) { [weak self] _ in
            self?.checkAllGroups()
        }
    }

    func checkAllGroups() {
        guard !isChecking else { return }

        isChecking = true

        let dispatchGroup = DispatchGroup()

        for (index, group) in groups.enumerated() {
            dispatchGroup.enter()
            checkGroup(group, at: index) {
                dispatchGroup.leave()
            }
        }

        dispatchGroup.notify(queue: .main) { [weak self] in
            self?.isChecking = false
            self?.updateOverallStatus()
            NotificationCenter.default.post(name: NSNotification.Name("NetworkStatusChanged"), object: nil)
        }
    }

    private func checkGroup(_ group: DetectionGroup, at index: Int, completion: @escaping () -> Void) {
        let urls = group.urls
        var results: [URLCheckResult] = []
        let dispatchGroup = DispatchGroup()

        for url in urls {
            dispatchGroup.enter()
            checkURL(url) { result in
                results.append(result)
                dispatchGroup.leave()
            }
        }

        dispatchGroup.notify(queue: .main) { [weak self] in
            if index < self?.groupResults.count ?? 0 {
                self?.groupResults[index].urlResults = results
                self?.groupResults[index].lastChecked = Date()
            }
            completion()
        }
    }

    private func checkURL(_ urlString: String, completion: @escaping (URLCheckResult) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(URLCheckResult(url: urlString, status: .error))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "HEAD"
        request.timeoutInterval = 5.0

        let startTime = Date()

        let task = URLSession.shared.dataTask(with: request) { _, response, error in
            let responseTime = Date().timeIntervalSince(startTime)

            DispatchQueue.main.async {
                if let error = error {
                    let nsError = error as NSError
                    if nsError.code == NSURLErrorTimedOut {
                        completion(URLCheckResult(url: urlString, status: .timeout, responseTime: responseTime))
                    } else if nsError.code == NSURLErrorCannotFindHost ||
                              nsError.code == NSURLErrorCannotConnectToHost {
                        completion(URLCheckResult(url: urlString, status: .blocked, responseTime: responseTime))
                    } else {
                        completion(URLCheckResult(url: urlString, status: .error, responseTime: responseTime))
                    }
                } else if let httpResponse = response as? HTTPURLResponse {
                    if (200...399).contains(httpResponse.statusCode) {
                        completion(URLCheckResult(url: urlString, status: .accessible, responseTime: responseTime))
                    } else {
                        completion(URLCheckResult(url: urlString, status: .error, responseTime: responseTime))
                    }
                } else {
                    completion(URLCheckResult(url: urlString, status: .error, responseTime: responseTime))
                }
            }
        }

        task.resume()
    }

    private func updateOverallStatus() {
        let allStatuses = groupResults.flatMap { $0.urlResults.map { $0.status } }

        if allStatuses.isEmpty {
            overallStatus = .unknown
        } else if allStatuses.allSatisfy({ $0 == .accessible }) {
            overallStatus = .allAccessible
        } else if allStatuses.allSatisfy({ $0 == .blocked || $0 == .timeout || $0 == .error }) {
            overallStatus = .blocked
        } else {
            overallStatus = .partiallyAccessible
        }
    }
}
