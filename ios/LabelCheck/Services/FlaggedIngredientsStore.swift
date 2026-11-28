import Foundation
import SwiftData

@MainActor
final class FlaggedIngredientsStore: ObservableObject {
    @Published private(set) var items: [String] = []

    private let context: ModelContext

    init(modelContext: ModelContext) {
        self.context = modelContext
        LegacyFlaggedIngredientsMigration.migrateIfNeeded(context: modelContext)
        reload()
    }

    var isEmpty: Bool { items.isEmpty }

    func reload() {
        var descriptor = FetchDescriptor<FlaggedIngredient>(
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )
        descriptor.fetchLimit = 200
        let rows = (try? context.fetch(descriptor)) ?? []
        items = rows.map(\.text)
    }

    func add(_ raw: String) throws {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let key = trimmed.lowercased()
        let descriptor = FetchDescriptor<FlaggedIngredient>(
            predicate: #Predicate { $0.normalized == key }
        )
        if let existing = try? context.fetch(descriptor), !existing.isEmpty {
            return
        }
        context.insert(FlaggedIngredient(text: trimmed))
        try context.save()
        reload()
    }

    func delete(at offsets: IndexSet) {
        var descriptor = FetchDescriptor<FlaggedIngredient>(
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )
        guard let rows = try? context.fetch(descriptor) else { return }
        for index in offsets {
            guard rows.indices.contains(index) else { continue }
            context.delete(rows[index])
        }
        try? context.save()
        reload()
    }
}