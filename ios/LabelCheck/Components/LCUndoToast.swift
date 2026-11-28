import SwiftUI
import LabelCheckCore

struct LCUndoToast: View {
    let productName: String
    let onUndo: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: LCSpacing.sm) {
            Text("Removed \(productName)")
                .font(.subheadline)
                .lineLimit(1)
                .foregroundStyle(LCColors.primaryText)

            Spacer(minLength: LCSpacing.xs)

            Button("Undo") {
                LCHaptics.light()
                onUndo()
            }
            .font(.subheadline.weight(.semibold))
            .frame(minHeight: LCSpacing.minTouchTarget)
        }
        .padding(.horizontal, LCSpacing.md)
        .padding(.vertical, LCSpacing.xs)
        .background(.ultraThinMaterial, in: Capsule())
        .shadow(color: LCColors.charcoal.opacity(0.08), radius: 8, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Double-tap Undo to restore this item")
        .onAppear {
            Task {
                try? await Task.sleep(for: .seconds(4))
                onDismiss()
            }
        }
    }
}