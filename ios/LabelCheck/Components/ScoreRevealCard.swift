import SwiftUI
import LabelCheckCore

/// Processing score with animated vertical mask reveal (Reduce Motion → instant).
struct ScoreRevealCard: View {
    let product: ScannedProduct
    @Binding var revealProgress: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: LCSpacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(product.processingScore.score)")
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .foregroundStyle(LabelCheckTheme.bandColor(product.processingScore.band))
                    .lcDynamicTypeContentSize()
                    .accessibilityLabel("Processing score \(product.processingScore.score) out of 100")
                    .accessibilityValue(product.processingScore.band.displayTitle)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Processing score")
                        .font(.headline)
                    Text(product.processingScore.band.displayTitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                if let nova = product.novaGroup {
                    Text("NOVA \(nova)")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(LCColors.sage, in: Capsule())
                }
            }

            Text(product.processingScore.summary)
                .font(.subheadline)

            ForEach(product.processingScore.factors, id: \.self) { factor in
                Label(factor, systemImage: "circle.fill")
                    .font(.caption)
                    .labelStyle(.titleAndIcon)
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.secondary)
            }

            Text("For information only—not medical or dietary advice.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(LCSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .mask {
            ScoreRevealMask(progress: revealProgress)
        }
    }
}

private struct ScoreRevealMask: Shape {
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let clamped = max(0, min(1, progress))
        var path = Path()
        path.addRect(CGRect(
            x: 0,
            y: 0,
            width: rect.width,
            height: rect.height * clamped
        ))
        return path
    }
}