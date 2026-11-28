import SwiftUI

enum LCAccessibility {
    /// Secondary text tuned for ~4.5:1 on Paper (#FAFAF8) with Charcoal family.
    static let secondaryTextOpacity: CGFloat = 0.72
    static let tertiaryTextOpacity: CGFloat = 0.55

    static var secondaryText: Color {
        LCColors.charcoal.opacity(secondaryTextOpacity)
    }

    static var tertiaryText: Color {
        LCColors.charcoal.opacity(tertiaryTextOpacity)
    }
}

extension View {
    /// Standard touch target + Button trait for custom tappable rows.
    func lcTappableRow(label: String, hint: String? = nil) -> some View {
        frame(minHeight: LCSpacing.minTouchTarget)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(hint ?? "")
    }

    /// Prevent runaway layout on dense numeric heroes while keeping Dynamic Type elsewhere.
    func lcDynamicTypeContentSize() -> some View {
        dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }
}