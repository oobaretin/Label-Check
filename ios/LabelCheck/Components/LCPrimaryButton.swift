import SwiftUI

/// Single primary CTA — full width, thumb-friendly (Fitts).
struct LCPrimaryButton: View {
    let title: String
    let systemImage: String?
    let action: () -> Void

    init(_ title: String, systemImage: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    var body: some View {
        Button(action: {
            LCHaptics.light()
            action()
        }) {
            HStack(spacing: LCSpacing.xs) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .contentTransition(.symbolEffect(.replace))
                }
                Text(title)
                    .font(LabelCheckTypography.scalable(.body, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: LCSpacing.minTouchTarget)
        }
        .buttonStyle(.borderedProminent)
        .tint(LCColors.accent)
        .accessibilityAddTraits(.isButton)
    }
}