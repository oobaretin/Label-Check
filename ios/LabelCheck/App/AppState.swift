import Foundation
import SwiftData
import LabelCheckCore

@MainActor
final class AppState: ObservableObject {
    @Published var hasCompletedOnboarding: Bool
    @Published var pantry: PantryStore
    @Published var flaggedIngredients: FlaggedIngredientsStore
    @Published var subscription: SubscriptionManager
    @Published var settings: AppSettings
    @Published var lookup: ProductLookupService
    @Published var storageIsEphemeral: Bool

    let network = NetworkMonitor()

    func reloadLookup() {
        let key = settings.usdaAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
        lookup = ProductLookupService(usdaAPIKey: key.isEmpty ? nil : key)
    }

    init(modelContext: ModelContext, storageIsEphemeral: Bool = false) {
        self.storageIsEphemeral = storageIsEphemeral
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: AppKeys.onboardingDone)
        pantry = PantryStore(modelContext: modelContext)
        flaggedIngredients = FlaggedIngredientsStore(modelContext: modelContext)
        subscription = SubscriptionManager()
        let appSettings = AppSettings()
        let usdaKey = appSettings.usdaAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
        settings = appSettings
        lookup = ProductLookupService(usdaAPIKey: usdaKey.isEmpty ? nil : usdaKey)
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: AppKeys.onboardingDone)
    }

    var isPro: Bool { subscription.isPro }
    var pantryLimit: Int { isPro ? Int.max : PantryStore.freeCap }
}