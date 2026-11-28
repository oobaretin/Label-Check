import Foundation
import Observation
import SwiftUI

@Observable
@MainActor
final class OnboardingViewModel {
    let pages: [(title: String, body: String, symbol: String)] = [
        ("Quick label reality check", "Scan a barcode for an honest read on how processed a product is—not full diet coaching.", "barcode.viewfinder"),
        ("Processing score", "We combine NOVA data and ingredient heuristics into one simple score.", "chart.bar.fill"),
        ("Your pantry shelf", "Save favorites (15 on free) and compare over time.", "cabinet.fill")
    ]

    var page = 0
    /// 0 = none, 1 = icon, 2 = title, 3 = body
    var revealStep = 0

    var isLastPage: Bool { page == pages.count - 1 }

    var primaryTitle: String { isLastPage ? "Get started" : "Continue" }

    func advance(onComplete: () -> Void) {
        if isLastPage {
            onComplete()
        } else {
            page += 1
            revealStep = 0
        }
    }

    func runRevealSequence() async {
        if LCMotion.reduceMotion {
            revealStep = 3
            return
        }
        revealStep = 1
        try? await Task.sleep(for: .milliseconds(90))
        revealStep = 2
        try? await Task.sleep(for: .milliseconds(90))
        revealStep = 3
    }
}