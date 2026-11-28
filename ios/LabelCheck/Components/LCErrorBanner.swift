import SwiftUI

struct LCErrorBanner: View {
    let message: String
    var onRetry: (() -> Void)?

    var body: some View {
        HStack(alignment: .top, spacing: LCSpacing.sm) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(LCColors.destructive)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: LCSpacing.xxs) {
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(LCColors.primaryText)

                if let onRetry {
                    Button("Try again", action: onRetry)
                        .accessibilityHint("Retries the last action")
                        .font(.subheadline.weight(.semibold))
                        .accessibilityHint("Reloads your pantry shelf")
                }
            }
            Spacer(minLength: 0)
        }
        .padding(LCSpacing.md)
        .background(LCColors.destructive.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}