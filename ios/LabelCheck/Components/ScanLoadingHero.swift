import SwiftUI

/// Immediate visual feedback while OFF lookup runs (under ~400ms perceived response).
struct ScanLoadingHero: View {
    let barcode: String

    var body: some View {
        VStack(alignment: .leading, spacing: LCSpacing.sm) {
            HStack(spacing: LCSpacing.sm) {
                ProgressView()
                    .tint(LCColors.leaf)
                Text("Looking up product")
                    .font(LabelCheckTypography.brand(size: 17, weight: .semibold))
                    .foregroundStyle(LCColors.primaryText)
            }

            Text("Barcode \(barcode)")
                .font(.caption)
                .foregroundStyle(LCColors.charcoal.opacity(0.6))

            VStack(alignment: .leading, spacing: LCSpacing.xs) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(LCColors.sage)
                    .frame(height: 140)

                RoundedRectangle(cornerRadius: 4)
                    .fill(LCColors.sage)
                    .frame(height: 20)

                RoundedRectangle(cornerRadius: 4)
                    .fill(LCColors.sage)
                    .frame(width: 160, height: 14)
            }
            .redacted(reason: .placeholder)
        }
        .padding(LCSpacing.md)
        .background(.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Looking up product, barcode \(barcode)")
    }
}