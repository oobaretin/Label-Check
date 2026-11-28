import SwiftUI

enum LCAccessibility {
    static var secondaryText: Color { LCColors.secondaryLabel }
    static var tertiaryText: Color { LCColors.secondaryLabel.opacity(0.85) }
}

extension View {
    func lcTappableRow(label: String, hint: String? = nil) -> some View {
        frame(minHeight: LCSpacing.minTouchTarget)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(hint ?? "")
    }

    func lcDynamicTypeContentSize() -> some View {
        dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }
}