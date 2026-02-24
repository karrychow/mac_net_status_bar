import Cocoa
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    var networkMonitor: NetworkMonitor!

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon - make this a menu bar only app
        NSApp.setActivationPolicy(.accessory)

        // Initialize network monitor
        networkMonitor = NetworkMonitor()

        // Create status bar item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "network", accessibilityDescription: "Network Status")
            button.action = #selector(handleClick)
            button.target = self
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        // Create popover
        popover = NSPopover()
        popover.contentSize = NSSize(width: 360, height: 500)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(
            rootView: PopoverView(networkMonitor: networkMonitor)
        )

        // Start monitoring
        networkMonitor.startMonitoring()

        // Update status bar icon based on network status
        setupStatusObserver()
    }

    @objc func handleClick(_ sender: Any?) {
        guard let event = NSApp.currentEvent else { return }

        if let button = statusItem.button {
            if event.type == .rightMouseUp {
                // Right click shows menu
                statusItem.menu = createMenu()
                statusItem.button?.performClick(nil)
                // Clear menu after showing to allow left click to work
                DispatchQueue.main.async {
                    self.statusItem.menu = nil
                }
            } else {
                // Left click shows popover
                if popover.isShown {
                    popover.performClose(nil)
                } else {
                    popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                    networkMonitor.checkAllGroups()
                }
            }
        }
    }

    func createMenu() -> NSMenu {
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "设置", action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "退出", action: #selector(quitApp), keyEquivalent: "q"))
        return menu
    }

    @objc func openSettings() {
        let settingsView = SettingsView(networkMonitor: networkMonitor)
        let hostingController = NSHostingController(rootView: settingsView)
        let window = NSWindow(contentViewController: hostingController)
        window.title = "设置"
        window.setContentSize(NSSize(width: 500, height: 600))
        window.styleMask = [.titled, .closable]
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    func setupStatusObserver() {
        // Observe network status changes to update icon
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("NetworkStatusChanged"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.updateStatusIcon()
        }
    }

    func updateStatusIcon() {
        guard let button = statusItem.button else { return }

        let status = networkMonitor.overallStatus
        let iconName: String
        let tintColor: NSColor

        switch status {
        case .allAccessible:
            iconName = "checkmark.circle.fill"
            tintColor = .systemGreen
        case .partiallyAccessible:
            iconName = "exclamationmark.triangle.fill"
            tintColor = .systemYellow
        case .blocked:
            iconName = "xmark.circle.fill"
            tintColor = .systemRed
        case .unknown:
            iconName = "network"
            tintColor = .systemGray
        }

        let image = NSImage(systemSymbolName: iconName, accessibilityDescription: "Network Status")
        image?.isTemplate = true
        button.image = image
        button.contentTintColor = tintColor
    }

    func applicationWillTerminate(_ notification: Notification) {
        networkMonitor.stopMonitoring()
    }
}
