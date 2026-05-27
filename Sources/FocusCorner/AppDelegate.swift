import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var store: TaskStore!
    private var engine: TimerEngine!
    private var launchAtLoginController: LaunchAtLoginController!
    private var menuBarController: MenuBarController!
    private var overlayPanel: OverlayPanel!

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        store = TaskStore()
        engine = TimerEngine(store: store)
        launchAtLoginController = LaunchAtLoginController()
        launchAtLoginController.enableWhenRunningFromApplications()
        menuBarController = MenuBarController(
            store: store,
            engine: engine,
            launchAtLoginController: launchAtLoginController
        )
        overlayPanel = OverlayPanel(engine: engine)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}
