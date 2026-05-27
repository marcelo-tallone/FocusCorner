import AppKit
import SwiftUI

final class MenuBarController: NSObject {
    private let statusItem: NSStatusItem
    private let popover = NSPopover()
    private let store: TaskStore
    private let engine: TimerEngine
    private let launchAtLoginController: LaunchAtLoginController

    init(store: TaskStore, engine: TimerEngine, launchAtLoginController: LaunchAtLoginController) {
        self.store = store
        self.engine = engine
        self.launchAtLoginController = launchAtLoginController
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        super.init()

        configureStatusItem()
        configurePopover()
    }

    private func configureStatusItem() {
        guard let button = statusItem.button else { return }
        button.image = NSImage(systemSymbolName: "timer", accessibilityDescription: "FocusCorner")
        button.title = "FC"
        button.action = #selector(togglePopover)
        button.target = self
    }

    private func configurePopover() {
        popover.behavior = .transient
        popover.contentSize = NSSize(width: 560, height: 560)
        popover.contentViewController = NSHostingController(
            rootView: SettingsView(
                store: store,
                engine: engine,
                launchAtLoginController: launchAtLoginController
            )
        )
    }

    @objc private func togglePopover() {
        guard let button = statusItem.button else { return }

        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
