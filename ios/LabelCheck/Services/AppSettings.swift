import Foundation
import Combine

@MainActor
final class AppSettings: ObservableObject {
    private static let keychainAccount = "labelcheck.usda.apiKey"

    @Published var enrichWithUSDA: Bool {
        didSet { UserDefaults.standard.set(enrichWithUSDA, forKey: "labelcheck.enrich.usda") }
    }

    @Published var usdaAPIKey: String {
        didSet { persistUSDAKey(usdaAPIKey) }
    }

    init() {
        enrichWithUSDA = UserDefaults.standard.bool(forKey: "labelcheck.enrich.usda")
        Self.migrateUSDAKeyFromUserDefaultsIfNeeded()
        usdaAPIKey = KeychainStorage.read(account: Self.keychainAccount) ?? ""
    }

    private func persistUSDAKey(_ value: String) {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            try? KeychainStorage.delete(account: Self.keychainAccount)
        } else {
            try? KeychainStorage.save(trimmed, account: Self.keychainAccount)
        }
    }

    private static func migrateUSDAKeyFromUserDefaultsIfNeeded() {
        guard KeychainStorage.read(account: Self.keychainAccount) == nil,
              let legacy = UserDefaults.standard.string(forKey: AppKeys.usdaAPIKey),
              !legacy.isEmpty else { return }
        try? KeychainStorage.save(legacy, account: Self.keychainAccount)
        UserDefaults.standard.removeObject(forKey: AppKeys.usdaAPIKey)
    }
}