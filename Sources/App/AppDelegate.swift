import AppKit
import SwiftUI
import Combine

class AppDelegate: NSObject, NSApplicationDelegate {

    var statusItem: NSStatusItem!
    var touchBarWindowController: TouchBarWindowController?
    var countdownTaskModel: CountdownTaskModel!

    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        countdownTaskModel = CountdownTaskModel()

        setupStatusItem()
        setupTouchBarWindow()
        setupGlobalTouchBarSubscription()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }

    // MARK: - Status Item (菜单栏常驻)

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "timer", accessibilityDescription: "PixelCountdown")
            button.action = #selector(toggleWindow)
            button.target = self
        }

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "打开设置", action: #selector(showWindow), keyEquivalent: "o"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "退出", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem.menu = menu
    }

    @objc private func toggleWindow() {
        if let window = NSApp.windows.first, window.isVisible {
            window.orderOut(nil)
        } else {
            showWindow()
        }
    }

    @objc private func showWindow() {
        let contentView = ContentView(model: countdownTaskModel)

        let hostingController = NSHostingController(rootView: contentView)

        if NSApp.windows.isEmpty {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 400, height: 320),
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = "PixelCountdown"
            window.center()
            window.contentViewController = hostingController
            window.makeKeyAndOrderFront(nil)
        } else {
            NSApp.windows.first?.contentViewController = hostingController
            NSApp.windows.first?.makeKeyAndOrderFront(nil)
        }
    }

    // MARK: - Touch Bar 全局显示

    private func setupTouchBarWindow() {
        touchBarWindowController = TouchBarWindowController(model: countdownTaskModel)
        touchBarWindowController?.showWindow(nil)
    }

    private func setupGlobalTouchBarSubscription() {
        // 监听任务状态变化，刷新 Touch Bar
        countdownTaskModel.$isRunning
            .sink { [weak self] isRunning in
                if isRunning {
                    self?.touchBarWindowController?.ensureTouchBarVisible()
                }
            }
            .store(in: &cancellables)
    }
}
