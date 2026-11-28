import Foundation
import SwiftData

enum LegacyFlaggedIngredientsMigration {
    private static let didMigrateKey = "labelcheck.flagged.swiftdata.migrated"

    static func migrateIfNeeded(context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: didMigrateKey) else { return }

        let legacy = UserDefaults.standard.stringArray(forKey: AppKeys.flaggedIngredients) ?? []
        for item in legacy {
            let trimmed = item.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            insertIfNew(trimmed, context: context)
        }

        try? context.save()
        UserDefaults.standard.set(true, forKey: didMigrateKey)
        UserDefaults.standard.removeObject(forKey: AppKeys.flaggedIngredients)
    }

    private static func insertIfNew(_ text: String, context: ModelContext) {
        let key = text.lowercased()
        let descriptor = FetchDescriptor<FlaggedIngredient>(
            predicate: #Predicate { $0.normalized == key }
        )
        if let count = try? context.fetch(descriptor).count, count > 0 { return }
        context.insert(FlaggedIngredient(text: text))
    }
}