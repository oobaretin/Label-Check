import SwiftData

enum LabelCheckModelContainer {
    static let schema = Schema([
        PantryItem.self,
        ScanHistoryEntry.self,
        FlaggedIngredient.self
    ])

    static func make() throws -> ModelContainer {
        let config = ModelConfiguration(
            "LabelCheck",
            schema: schema,
            isStoredInMemoryOnly: false
        )
        return try ModelContainer(for: schema, configurations: [config])
    }
}