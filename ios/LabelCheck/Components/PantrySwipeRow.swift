import SwiftUI
import LabelCheckCore

struct PantrySwipeRow: View {
    let product: ScannedProduct
    var showDate = false
    var onDelete: () -> Void

    @State private var offset: CGFloat = 0
    @State private var isRemoving = false

    private let deleteWidth: CGFloat = 96
    private let deleteThreshold: CGFloat = 88

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack {
                Spacer()
                Button(role: .destructive) {
                    commitDelete()
                } label: {
                    Label("Remove", systemImage: "trash")
                        .labelStyle(.iconOnly)
                        .font(.body.weight(.semibold))
                        .frame(width: deleteWidth, height: LCSpacing.minTouchTarget)
                }
                .opacity(min(1, Double(-offset / 40)))
                .accessibilityLabel("Remove \(product.name) from pantry")
            }
            .background(LCColors.destructive.opacity(0.12))

            PantryRow(product: product, showDate: showDate)
                .background(LCColors.background)
                .offset(x: offset)
                .gesture(dragGesture)
        }
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .opacity(isRemoving ? 0 : 1)
        .scaleEffect(isRemoving ? 0.92 : 1)
        .accessibilityAction(named: "Delete") {
            commitDelete()
        }
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 12, coordinateSpace: .local)
            .onChanged { value in
                let raw = min(0, value.translation.width)
                offset = RubberBand.translation(raw, limit: -deleteThreshold * 1.8)
            }
            .onEnded { value in
                let projected = value.translation.width + value.predictedEndTranslation.width * 0.12
                if projected < -deleteThreshold {
                    commitDelete()
                } else {
                    withAnimation(LCAnimation.preferred(LCAnimation.rubberBand, reduceMotion: LCMotion.reduceMotion)) {
                        offset = 0
                    }
                    if abs(value.translation.width) > 20 {
                        LCHaptics.light()
                    }
                }
            }
    }

    private func commitDelete() {
        guard !isRemoving else { return }
        withAnimation(LCAnimation.preferred(LCAnimation.snappy, reduceMotion: LCMotion.reduceMotion)) {
            isRemoving = true
            offset = -420
        }
        LCHaptics.success()
        onDelete()
    }
}