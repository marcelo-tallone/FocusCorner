import Foundation
import ServiceManagement

@MainActor
final class LaunchAtLoginController: ObservableObject {
    @Published private(set) var isEnabled = false
    @Published var lastErrorMessage: String?

    init() {
        refresh()
    }

    func refresh() {
        isEnabled = SMAppService.mainApp.status == .enabled
    }

    func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                if SMAppService.mainApp.status != .enabled {
                    try SMAppService.mainApp.register()
                }
            } else {
                if SMAppService.mainApp.status == .enabled {
                    try SMAppService.mainApp.unregister()
                }
            }

            lastErrorMessage = nil
            refresh()
        } catch {
            lastErrorMessage = error.localizedDescription
            refresh()
        }
    }

    func enableWhenRunningFromApplications() {
        let appPath = URL(fileURLWithPath: Bundle.main.bundlePath).standardizedFileURL.path
        guard appPath == "/Applications/FocusCorner.app" else {
            refresh()
            return
        }

        setEnabled(true)
    }
}
