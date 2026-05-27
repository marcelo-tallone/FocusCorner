import SwiftUI

struct SettingsView: View {
    @ObservedObject var store: TaskStore
    @ObservedObject var engine: TimerEngine
    @ObservedObject var launchAtLoginController: LaunchAtLoginController

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header

            Divider()

            appControls

            Divider()

            if engine.isRunning {
                runningControls
                Divider()
            }

            taskList
        }
        .padding(16)
        .frame(width: 560, height: 560, alignment: .topLeading)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("FocusCorner")
                    .font(.title2.bold())
                Text("Tareas programadas y temporizador")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                store.addDefaultTask()
            } label: {
                Label("Agregar", systemImage: "plus")
            }
        }
    }

    private var appControls: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(
                "Abrir al iniciar sesion",
                isOn: Binding(
                    get: { launchAtLoginController.isEnabled },
                    set: { launchAtLoginController.setEnabled($0) }
                )
            )
            .toggleStyle(.switch)

            if let error = launchAtLoginController.lastErrorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .lineLimit(2)
            }

            HStack {
                Spacer()

                Button {
                    NSApplication.shared.terminate(nil)
                } label: {
                    Label("Salir", systemImage: "power")
                }
            }
        }
    }

    private var runningControls: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(engine.activeTaskTitle ?? "Focus")
                    .font(.headline)
                Text(engine.timeText)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Color(hex: engine.activeTaskColorHex))
            }

            Spacer()

            Button {
                engine.isPaused ? engine.resume() : engine.pause()
            } label: {
                Label(
                    engine.isPaused ? "Reanudar" : "Pausar",
                    systemImage: engine.isPaused ? "play.fill" : "pause.fill"
                )
            }

            Button(role: .destructive) {
                engine.stop()
            } label: {
                Label("Detener", systemImage: "stop.fill")
            }
        }
    }

    private var taskList: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach($store.tasks) { $task in
                    TaskEditor(
                        task: $task,
                        onStart: { engine.start(task: task) },
                        onDelete: { store.delete(task) }
                    )
                }
            }
            .padding(.trailing, 4)
        }
    }
}

struct TaskEditor: View {
    @Binding var task: FocusTask
    var onStart: () -> Void
    var onDelete: () -> Void

    private let weekdays = Array(1...7)
    private let colorOptions: [(name: String, hex: String)] = [
        ("Blanco", "#FFFFFF"),
        ("Verde", "#7CFF8B"),
        ("Celeste", "#7DD3FC"),
        ("Amarillo", "#FDE047"),
        ("Naranja", "#FDBA74"),
        ("Rosa", "#FDA4AF"),
        ("Violeta", "#C4B5FD")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                TextField("Nombre", text: $task.title)
                    .textFieldStyle(.roundedBorder)

                Text("Activa")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Toggle("", isOn: $task.isEnabled)
                    .toggleStyle(.switch)
                    .labelsHidden()
            }

            HStack(alignment: .top, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Duracion")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 8) {
                        Picker("Horas", selection: durationHoursBinding) {
                            ForEach(0...12, id: \.self) { hour in
                                Text("\(hour) h").tag(hour)
                            }
                        }
                        .frame(width: 100)

                        Picker("Min", selection: durationMinutesBinding) {
                            ForEach([0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55], id: \.self) { minute in
                                Text("\(minute) min").tag(minute)
                            }
                        }
                        .frame(width: 118)
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Inicio")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 8) {
                        Picker("Hora", selection: $task.hour) {
                            ForEach(0..<24, id: \.self) { hour in
                                Text(String(format: "%02d", hour)).tag(hour)
                            }
                        }
                        .frame(width: 86)

                        Picker("Min", selection: $task.minute) {
                            ForEach(0..<60, id: \.self) { minute in
                                Text(String(format: "%02d", minute)).tag(minute)
                            }
                        }
                        .frame(width: 86)
                    }
                }

                Spacer()
            }

            HStack(spacing: 8) {
                Text("Color")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                ForEach(colorOptions, id: \.hex) { option in
                    Button {
                        task.colorHex = option.hex
                    } label: {
                        Circle()
                            .fill(Color(hex: option.hex))
                            .frame(width: 18, height: 18)
                            .overlay {
                                Circle()
                                    .stroke(.primary.opacity(task.colorHex == option.hex ? 0.9 : 0.2), lineWidth: task.colorHex == option.hex ? 3 : 1)
                            }
                    }
                    .buttonStyle(.plain)
                    .help(option.name)
                }

                Spacer()
            }

            HStack(spacing: 6) {
                ForEach(weekdays, id: \.self) { weekday in
                    Button {
                        toggleWeekday(weekday)
                    } label: {
                        Text(weekday.weekdayShortName)
                            .font(.caption.weight(.semibold))
                            .frame(width: 34, height: 24)
                    }
                    .buttonStyle(.bordered)
                    .tint(task.weekdays.contains(weekday) ? .accentColor : .gray)
                }
            }

            HStack {
                Button {
                    onStart()
                } label: {
                    Label("Iniciar ahora", systemImage: "play.fill")
                }

                Spacer()

                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
        .padding(12)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func toggleWeekday(_ weekday: Int) {
        if task.weekdays.contains(weekday) {
            task.weekdays.remove(weekday)
        } else {
            task.weekdays.insert(weekday)
        }
    }

    private var durationHoursBinding: Binding<Int> {
        Binding(
            get: { task.durationMinutes / 60 },
            set: { newHours in
                let minutes = task.durationMinutes % 60
                task.durationMinutes = max(1, (newHours * 60) + minutes)
            }
        )
    }

    private var durationMinutesBinding: Binding<Int> {
        Binding(
            get: { task.durationMinutes % 60 },
            set: { newMinutes in
                let hours = task.durationMinutes / 60
                task.durationMinutes = max(1, (hours * 60) + newMinutes)
            }
        )
    }
}
