import SwiftUI

struct LCEmptyState: View {
    let symbol: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: LCSpacing.md) {
            Image(systemName: symbol)
                .font(.system(size: 48))
                .foregroundStyle(LCColors.leaf)
                .modifier(EmptySymbolEffect())
                .accessibilityHidden(true)

            Text(title)
                .font(LabelCheckTypography.brand(size: 22, weight: .bold))
                .foregroundStyle(LCColors.primaryText)
                .multilineTextAlignment(.center)

            Text(message)
                .font(LabelCheckTypography.brand(size: 15))
                    .foregroundStyle(LCAccessibility.secondaryText)
                .multilineTextAlignment(.center)
        }
        .padding(LCSpacing.lg)
        .accessibilityElement(children: .combine)
    }
}

private struct EmptySymbolEffect: ViewModifier {
    func body(content: Content) -> some View {
        if LCMotion.reduceMotion {
            content
        } else {
            content.symbolEffect(.pulse, options: .nonRepeating)
        }
    }
}