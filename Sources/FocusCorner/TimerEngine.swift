import AppKit
import Foundation
import UserNotifications

final class TimerEngine: ObservableObject {
    @Published private(set) var remainingSeconds: Int = 0
    @Published private(set) var activeTaskTitle: String?
    @Published private(set) var activeTaskColorHex = "#FFFFFF"
    @Published private(set) var isRunning = false
    @Published private(set) var isPaused = false

    private let store: TaskStore
    private var timer: Timer?
    private var firedScheduleKeys: Set<String> = []

    init(store: TaskStore) {
        self.store = store
        requestNotificationPermission()
        startTicker()
    }

    var timeText: String {
        let hours = remainingSeconds / 3600
        let minutes = (remainingSeconds % 3600) / 60
        let seconds = remainingSeconds % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }

        return String(format: "%02d:%02d", minutes, seconds)
    }

    func start(task: FocusTask) {
        start(title: task.title, durationMinutes: task.durationMinutes, colorHex: task.colorHex)
    }

    func start(title: String, durationMinutes: Int, colorHex: String = "#FFFFFF") {
        activeTaskTitle = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Focus" : title
        activeTaskColorHex = colorHex
        remainingSeconds = max(1, durationMinutes) * 60
        isRunning = true
        isPaused = false
    }

    func pause() {
        guard isRunning else { return }
        isPaused = true
    }

    func resume() {
        guard isRunning else { return }
        isPaused = false
    }

    func stop() {
        isRunning = false
        isPaused = false
        remainingSeconds = 0
        activeTaskTitle = nil
        activeTaskColorHex = "#FFFFFF"
    }

    private func startTicker() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    private func tick() {
        if isRunning {
            guard isPaused == false else { return }

            remainingSeconds -= 1

            if remainingSeconds <= 0 {
                finishCurrentTask()
            }
        } else {
            startScheduledTaskIfNeeded()
        }
    }

    private func finishCurrentTask() {
        let finishedTitle = activeTaskTitle ?? "Tarea"
        stop()
        showCompletionNotification(title: finishedTitle)
        NSSound(named: "Glass")?.play()
    }

    private func startScheduledTaskIfNeeded(date: Date = Date()) {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day, .weekday, .hour, .minute], from: date)
        guard let year = components.year,
              let month = components.month,
              let day = components.day,
              let weekday = components.weekday,
              let hour = components.hour,
              let minute = components.minute else {
            return
        }

        let matchingTask = store.tasks.first { task in
            task.isEnabled &&
            task.hour == hour &&
            task.minute == minute &&
            task.weekdays.contains(weekday)
        }

        guard let task = matchingTask else { return }

        let scheduleKey = "\(task.id.uuidString)-\(year)-\(month)-\(day)-\(hour)-\(minute)"
        guard firedScheduleKeys.contains(scheduleKey) == false else { return }

        firedScheduleKeys.insert(scheduleKey)
        start(task: task)
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    private func showCompletionNotification(title: String) {
        let content = UNMutableNotificationContent()
        content.title = "FocusCorner"
        content.body = "Termino: \(title)"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request)
    }
}
