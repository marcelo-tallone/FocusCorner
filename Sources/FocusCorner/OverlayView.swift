import SwiftUI

struct OverlayView: View {
    @ObservedObject var engine: TimerEngine

    var body: some View {
        ZStack {
            if engine.isRunning {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(engine.timeText)
                        .font(.system(size: 52, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Color(hex: engine.activeTaskColorHex))
                        .shadow(color: .black.opacity(0.7), radius: 8, x: 0, y: 2)

                    if let title = engine.activeTaskTitle {
                        Text(title)
                            .font(.system(size: 13, weight: .semibold))
                            .lineLimit(1)
                            .foregroundStyle(Color(hex: engine.activeTaskColorHex).opacity(0.9))
                            .shadow(color: .black.opacity(0.7), radius: 4, x: 0, y: 1)
                        }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .frame(width: 250, height: 104, alignment: .trailing)
                .background {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(Color.black.opacity(0.30))
                        .overlay {
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .stroke(Color.white.opacity(0.12), lineWidth: 1)
                        }
                }
            }
        }
        .frame(width: 250, height: 104)
        .contentShape(Rectangle())
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)

        let red = Double((value >> 16) & 0xFF) / 255.0
        let green = Double((value >> 8) & 0xFF) / 255.0
        let blue = Double(value & 0xFF) / 255.0

        self.init(red: red, green: green, blue: blue)
    }
}
