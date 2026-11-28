import SwiftUI

/// Extra overscroll resistance on vertical scroll (empty / light lists).
struct RubberBandScrollModifier: ViewModifier {
  @State private var overscroll: CGFloat = 0

  func body(content: Content) -> some View {
    content
      .scrollBounceBehavior(.basedOnSize)
      .simultaneousGesture(
        DragGesture(minimumDistance: 4)
          .onChanged { value in
            guard abs(value.translation.height) > abs(value.translation.width) else { return }
            overscroll = value.translation.height
          }
          .onEnded { _ in
            withAnimation(LCAnimation.preferred(LCAnimation.rubberBand, reduceMotion: LCMotion.reduceMotion)) {
              overscroll = 0
            }
          },
        including: LCMotion.reduceMotion ? .subviews : .all
      )
      .offset(y: LCMotion.reduceMotion ? 0 : RubberBand.translation(overscroll, limit: 48) * 0.08)
  }
}

extension View {
    func rubberBandScroll() -> some View {
        modifier(RubberBandScrollModifier())
    }
}