import SwiftUI

/// Brand + semantic colors (Label Check spec).
enum LCColors {
    static let leaf = Color(hex: 0x2E8C57)
    static let sage = Color(hex: 0xE0F0E8)
    static let paper = Color(hex: 0xFAFAF8)
    static let charcoal = Color(hex: 0x1E2421)

    static let accent = leaf
    static let accentMuted = sage
    static let destructive = Color(red: 0.75, green: 0.22, blue: 0.22)

    /// Adaptive surfaces (dark mode safe).
    static var background: Color { Color(uiColor: .systemGroupedBackground) }
    static var cardBackground: Color { Color(uiColor: .secondarySystemGroupedBackground) }
    static var primaryText: Color { Color.primary }
    static var secondaryLabel: Color { Color.secondary }

    /// Brand-tinted muted fill that works on light/dark.
    static var accentMutedAdaptive: Color {
        leaf.opacity(0.18)
    }
}

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}