import SwiftUI
import LabelCheckCore

enum LabelCheckTheme {
    static let leaf = LCColors.leaf
    static let sage = LCColors.sage
    static let paper = LCColors.paper
    static let charcoal = LCColors.charcoal

    static let accent = LCColors.accent
    static let accentMuted = LCColors.accentMuted
    static let surface = LCColors.background
    static let ink = LCColors.primaryText

    static func bandColor(_ band: ProcessingScoreResult.Band) -> Color {
        switch band {
        case .minimal: return leaf
        case .moderate: return Color(red: 0.72, green: 0.62, blue: 0.18)
        case .heavy: return Color(red: 0.85, green: 0.45, blue: 0.20)
        case .ultra: return Color(red: 0.75, green: 0.22, blue: 0.22)
        }
    }
}

enum LabelCheckTypography {
    static let trackingRatio: CGFloat = -0.025

    /// Scales with Dynamic Type (SF Pro).
    static func scalable(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(style, design: .default).weight(weight)
    }

    static func brand(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func tracking(forSize size: CGFloat) -> CGFloat {
        size * trackingRatio
    }
}

struct LabelCheckWordmarkView: View {
    var size: CGFloat = 32
    var showTagline = true

    @ScaledMetric(relativeTo: .title2) private var scaledSize: CGFloat = 32

    private var effectiveSize: CGFloat { size > 0 ? size : scaledSize }
    private var taglineSize: CGFloat { effectiveSize * 0.25 }

    var body: some View {
        VStack(alignment: .leading, spacing: effectiveSize * 0.12) {
            HStack(spacing: effectiveSize * 0.08) {
                Text("Label")
                    .font(LabelCheckTypography.scalable(.title2, weight: .regular))
                    .foregroundStyle(LabelCheckTheme.charcoal)
                Text("Check")
                    .font(LabelCheckTypography.scalable(.title2, weight: .bold))
                    .foregroundStyle(LabelCheckTheme.leaf)
            }
            .kerning(LabelCheckTypography.tracking(forSize: effectiveSize))

            if showTagline {
                Text("Know the label.")
                    .font(LabelCheckTypography.scalable(.caption, weight: .medium))
                    .foregroundStyle(LCAccessibility.secondaryText)
                    .kerning(LabelCheckTypography.tracking(forSize: taglineSize))
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Label Check. Know the label.")
    }
}

struct LabelCheckBrandHeader: View {
    var useSageBackground = false

    var body: some View {
        Image(useSageBackground ? "BrandWordmarkOnSage" : "BrandWordmark")
            .resizable()
            .scaledToFit()
            .frame(maxWidth: 320)
            .accessibilityLabel("Label Check. Know the label.")
    }
}