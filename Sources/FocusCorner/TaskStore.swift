import Foundation

final class TaskStore: ObservableObject {
    @Published var tasks: [FocusTask] {
        didSet { save() }
    }

    private let defaultsKey = "focuscorner.tasks"

    init() {
        if let data = UserDefaults.standard.data(forKey: defaultsKey),
           let decoded = try? JSONDecoder().decode([FocusTask].self, from: data) {
            tasks = decoded
        } else {
            tasks = [.sample]
        }
    }

    func addDefaultTask() {
        tasks.append(
            FocusTask(
                title: "Nueva tarea",
                durationMinutes: 25,
                colorHex: "#FFFFFF",
                hour: 10,
                minute: 0,
                weekdays: [2, 3, 4, 5, 6],
                isEnabled: true
            )
        )
    }

    func delete(_ task: FocusTask) {
        tasks.removeAll { $0.id == task.id }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(tasks) else { return }
        UserDefaults.standard.set(data, forKey: defaultsKey)
    }
}
