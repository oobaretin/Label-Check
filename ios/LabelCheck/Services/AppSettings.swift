import Foundation
import Combine

@MainActor
final class AppSettings: ObservableObject {
    @Published var enrichWithUSDA: Bool {
        didSet { UserDefaults.standard.set(enrichWithUSDA, forKey: "labelcheck.enrich.usda") }
    }

    @Published var usdaAPIKey: String {
        didSet { UserDefaults.standard.set(usdaAPIKey, forKey: AppKeys.usdaAPIKey) }
    }

    init() {
        enrichWithUSDA = UserDefaults.standard.bool(forKey: "labelcheck.enrich.usda")
        usdaAPIKey = UserDefaults.standard.string(forKey: AppKeys.usdaAPIKey) ?? ""
    }
}