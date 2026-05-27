import Foundation

struct FocusTask: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var durationMinutes: Int
    var colorHex: String
    var hour: Int
    var minute: Int
    var weekdays: Set<Int>
    var isEnabled: Bool

    static let sample = FocusTask(
        title: "Trabajo profundo",
        durationMinutes: 45,
        colorHex: "#FFFFFF",
        hour: 9,
        minute: 0,
        weekdays: [2, 3, 4, 5, 6],
        isEnabled: true
    )

    var scheduledTimeText: String {
        String(format: "%02d:%02d", hour, minute)
    }

    init(
        id: UUID = UUID(),
        title: String,
        durationMinutes: Int,
        colorHex: String = "#FFFFFF",
        hour: Int,
        minute: Int,
        weekdays: Set<Int>,
        isEnabled: Bool
    ) {
        self.id = id
        self.title = title
        self.durationMinutes = durationMinutes
        self.colorHex = colorHex
        self.hour = hour
        self.minute = minute
        self.weekdays = weekdays
        self.isEnabled = isEnabled
    }

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case durationMinutes
        case colorHex
        case hour
        case minute
        case weekdays
        case isEnabled
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        title = try container.decode(String.self, forKey: .title)
        durationMinutes = try container.decode(Int.self, forKey: .durationMinutes)
        colorHex = try container.decodeIfPresent(String.self, forKey: .colorHex) ?? "#FFFFFF"
        hour = try container.decode(Int.self, forKey: .hour)
        minute = try container.decode(Int.self, forKey: .minute)
        weekdays = try container.decode(Set<Int>.self, forKey: .weekdays)
        isEnabled = try container.decode(Bool.self, forKey: .isEnabled)
    }
}

extension Int {
    var weekdayShortName: String {
        switch self {
        case 1: return "Dom"
        case 2: return "Lun"
        case 3: return "Mar"
        case 4: return "Mie"
        case 5: return "Jue"
        case 6: return "Vie"
        case 7: return "Sab"
        default: return ""
        }
    }
}
