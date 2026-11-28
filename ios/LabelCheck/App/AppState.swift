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

    func reloadLookup() {
        let key = settings.usdaAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
        lookup = ProductLookupService(usdaAPIKey: key.isEmpty ? nil : key)
    }

    init(modelContext: ModelContext) {
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: AppKeys.onboardingDone)
        let usdaKey = UserDefaults.standard.string(forKey: AppKeys.usdaAPIKey)
        pantry = PantryStore(modelContext: modelContext)
        flaggedIngredients = FlaggedIngredientsStore(modelContext: modelContext)
        subscription = SubscriptionManager()
        settings = AppSettings()
        lookup = ProductLookupService(usdaAPIKey: usdaKey)
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: AppKeys.onboardingDone)
    }

    var isPro: Bool { subscription.isPro }
    var pantryLimit: Int { isPro ? Int.max : PantryStore.freeCap }
}