import SwiftUI
import LabelCheckCore

struct ProductHeroCard: View {
    let product: ScannedProduct
    var namespace: Namespace.ID?
    var morphID: String
    var isSource: Bool

    init(
        product: ScannedProduct,
        namespace: Namespace.ID? = nil,
        morphID: String? = nil,
        isSource: Bool = false
    ) {
        self.product = product
        self.namespace = namespace
        self.morphID = morphID ?? product.barcode
        self.isSource = isSource
    }

    var body: some View {
        VStack(alignment: .leading, spacing: LCSpacing.sm) {
            productImage

            Text(product.name)
                .font(LabelCheckTypography.brand(size: 22, weight: .bold))
                .foregroundStyle(LCColors.primaryText)
                .fixedSize(horizontal: false, vertical: true)

            if let brand = product.brand {
                Text(brand)
                    .font(.subheadline)
                    .foregroundStyle(LCColors.charcoal.opacity(0.65))
            }

            Text("Barcode \(product.barcode)")
                .font(.caption)
                .foregroundStyle(LCColors.charcoal.opacity(0.5))
        }
        .padding(LCSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .modifier(HeroMorphModifier(id: morphID, namespace: namespace, isSource: isSource))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(product.name), barcode \(product.barcode)")
    }

    @ViewBuilder
    private var productImage: some View {
        if let url = product.imageURL {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                default:
                    imagePlaceholder
                }
            }
        } else {
            imagePlaceholder
        }
    }

    private var imagePlaceholder: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(LCColors.sage)
            .frame(height: 160)
            .overlay {
                Image(systemName: "photo")
                    .foregroundStyle(LCColors.charcoal.opacity(0.4))
            }
    }
}

private struct HeroMorphModifier: ViewModifier {
    let id: String
    let namespace: Namespace.ID?
    let isSource: Bool

    func body(content: Content) -> some View {
        if let namespace {
            content.matchedGeometryEffect(id: id, in: namespace, isSource: isSource)
        } else {
            content
        }
    }
}