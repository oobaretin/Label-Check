import SwiftUI
import LabelCheckCore

struct PantryListPlaceholder: View {
    var rowCount = 5

    var body: some View {
        List {
            ForEach(0 ..< rowCount, id: \.self) { _ in
                PantryRowPlaceholder()
            }
        }
        .listStyle(.insetGrouped)
        .redacted(reason: .placeholder)
        .allowsHitTesting(false)
        .accessibilityLabel("Loading pantry")
    }
}

private struct PantryRowPlaceholder: View {
    var body: some View {
        HStack(spacing: LCSpacing.sm) {
            Circle()
                .fill(LCColors.sage)
                .frame(width: 10, height: 10)
            VStack(alignment: .leading, spacing: 4) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(LCColors.sage)
                    .frame(height: 14)
                RoundedRectangle(cornerRadius: 4)
                    .fill(LCColors.sage)
                    .frame(width: 120, height: 10)
            }
        }
        .padding(.vertical, LCSpacing.xxs)
    }
}