import SwiftUI

@MainActor
enum LCMotion {
    static var reduceMotion: Bool {
        UIAccessibility.isReduceMotionEnabled
    }
}