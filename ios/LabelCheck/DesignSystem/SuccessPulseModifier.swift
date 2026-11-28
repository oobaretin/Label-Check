import SwiftUI

/// Brief scale + glow on success; haptic when triggered (respects Reduce Motion).
struct SuccessPulseModifier: ViewModifier {
    @Binding var trigger: Bool
    @State private var pulsing = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(pulsing ? 1.04 : 1)
            .shadow(color: LCColors.leaf.opacity(pulsing ? 0.35 : 0), radius: pulsing ? 12 : 0)
            .animation(
                LCMotion.reduceMotion ? LCAnimation.reduced : LCAnimation.snappy,
                value: pulsing
            )
            .onChange(of: trigger) { _, on in
                guard on else { return }
                LCHaptics.success()
                if LCMotion.reduceMotion {
                    trigger = false
                    return
                }
                pulsing = true
                Task {
                    try? await Task.sleep(for: .milliseconds(280))
                    pulsing = false
                    trigger = false
                }
            }
    }
}

extension View {
    func successPulse(trigger: Binding<Bool>) -> some View {
        modifier(SuccessPulseModifier(trigger: trigger))
    }
}