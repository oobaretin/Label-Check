import SwiftUI
import LabelCheckCore

struct PantryRow: View {
    let product: ScannedProduct
    var showDate = false

    var body: some View {
        HStack(spacing: LCSpacing.sm) {
            Circle()
                .fill(LabelCheckTheme.bandColor(product.processingScore.band))
                .frame(width: 10, height: 10)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(product.name)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(2)
                    .foregroundStyle(LCColors.primaryText)

                Text("\(product.processingScore.score) · \(product.processingScore.band.displayTitle)")
                    .font(LabelCheckTypography.scalable(.caption))
                    .foregroundStyle(LCAccessibility.secondaryText)

                if showDate {
                    Text(product.savedAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .frame(minHeight: LCSpacing.minTouchTarget)
        .accessibilityLabel("\(product.name), processing score \(product.processingScore.score), \(product.processingScore.band.displayTitle)")
    }
}