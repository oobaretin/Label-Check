import Foundation
import Observation
import StoreKit
import SwiftUI

@Observable
@MainActor
final class PaywallViewModel {
    var featuresVisible = false
    var plansVisible = false
    var errorMessage: String?
    var selectedProductID: String?

    let featureCopy: [(String, String)] = [
        ("Unlimited saved items", "cabinet.fill"),
        ("Full scan history", "clock.arrow.circlepath"),
        ("Export & share cards", "square.and.arrow.up"),
        ("Flag ingredients list", "flag.fill")
    ]

    func stagedReveal() async {
        if LCMotion.reduceMotion {
            featuresVisible = true
            plansVisible = true
            return
        }
        try? await Task.sleep(for: .milliseconds(180))
        withAnimation(LCAnimation.soft) {
            featuresVisible = true
        }
        try? await Task.sleep(for: .milliseconds(220))
        withAnimation(LCAnimation.soft) {
            plansVisible = true
        }
    }

    func pickDefaultProduct(from products: [Product]) {
        guard selectedProductID == nil else { return }
        if let yearly = products.first(where: { $0.id.contains("yearly") }) {
            selectedProductID = yearly.id
        } else {
            selectedProductID = products.first?.id
        }
    }

    func selectedProduct(from products: [Product]) -> Product? {
        guard let id = selectedProductID else { return products.first }
        return products.first { $0.id == id }
    }

    func secondaryProduct(from products: [Product]) -> Product? {
        products.first { $0.id != selectedProductID }
    }
}