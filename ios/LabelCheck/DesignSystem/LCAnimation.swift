import SwiftUI

enum LCAnimation {
    static let snappy = Animation.spring(response: 0.32, dampingFraction: 0.86)
    static let soft = Animation.spring(response: 0.45, dampingFraction: 0.82)
    static let rubberBand = Animation.interpolatingSpring(stiffness: 220, damping: 16)

    /// Use when Reduce Motion is enabled.
    static let reduced = Animation.easeInOut(duration: 0.2)

    static func preferred(_ standard: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? reduced : standard
    }
}