import SwiftUI
import UIKit

enum Style {
    static let accent = Color("Accent")
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x1A0A02)
    static let danger = Color(light: 0xC4001D, dark: 0xFF6961)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)
    static let background = Color(uiColor: .systemGroupedBackground)

    static let subjectPalette = [
        Color(light: 0x8944AB, dark: 0xC77DFF),
        Color(light: 0x00796B, dark: 0x4DD0B8),
        Color(light: 0x0A6BD8, dark: 0x4DA3FF),
        Color(light: 0xA05A00, dark: 0xFFB340),
        Color(light: 0xB0215F, dark: 0xFF7AB0)
    ]

    static func subjectColor(_ index: Int?) -> Color {
        subjectPalette[abs(index ?? 0) % subjectPalette.count]
    }

    static let locale = Locale(identifier: "pt_BR")

    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        calendar.timeZone = .current
        return calendar
    }

    static func format(_ date: Date, _ style: Date.FormatStyle) -> String {
        date.formatted(style.locale(locale))
    }

    /// Portuguese capitalizes only the first letter: "Dezembro de 2026".
    static func sentence(_ text: String) -> String {
        text.prefix(1).uppercased(with: locale) + text.dropFirst()
    }

    static func time(_ date: Date) -> String {
        format(date, .dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
    }
}

extension Color {
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}
