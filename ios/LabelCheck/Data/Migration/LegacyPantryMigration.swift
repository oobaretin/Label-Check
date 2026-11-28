import Foundation
import SwiftData
import LabelCheckCore

/// One-shot import from pre–SwiftData JSON files in Application Support.
enum LegacyPantryMigration {
    private static let didMigrateKey = "labelcheck.swiftdata.migrated"

    static func migrateIfNeeded(context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: didMigrateKey) else { return }

        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let pantryURL = dir.appendingPathComponent("pantry.json")
        let historyURL = dir.appendingPathComponent("scan_history.json")

        if let pantry: [ScannedProduct] = decode([ScannedProduct].self, from: pantryURL) {
            for (index, product) in pantry.enumerated() {
                insertPantry(product, sortOrder: index, context: context)
            }
        }

        if let history: [ScannedProduct] = decode([ScannedProduct].self, from: historyURL) {
            for product in history {
                insertHistory(product, context: context)
            }
        }

        try? context.save()
        UserDefaults.standard.set(true, forKey: didMigrateKey)

        renameLegacy(pantryURL)
        renameLegacy(historyURL)
    }

    private static func insertPantry(_ product: ScannedProduct, sortOrder: Int, context: ModelContext) {
        guard let data = try? ProductPayload.encode(product) else { return }
        let descriptor = FetchDescriptor<PantryItem>(
            predicate: #Predicate { $0.barcode == product.barcode }
        )
        if let existing = try? context.fetch(descriptor).first {
            existing.payload = data
            existing.savedAt = product.savedAt
            existing.sortOrder = sortOrder
        } else {
            context.insert(PantryItem(
                barcode: product.barcode,
                savedAt: product.savedAt,
                sortOrder: sortOrder,
                payload: data
            ))
        }
    }

    private static func insertHistory(_ product: ScannedProduct, context: ModelContext) {
        guard let data = try? ProductPayload.encode(product) else { return }
        context.insert(ScanHistoryEntry(
            barcode: product.barcode,
            scannedAt: product.savedAt,
            payload: data
        ))
    }

    private static func decode<T: Decodable>(_ type: T.Type, from url: URL) -> T? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private static func renameLegacy(_ url: URL) {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        let backup = url.deletingPathExtension().appendingPathExtension("json.bak")
        try? FileManager.default.removeItem(at: backup)
        try? FileManager.default.moveItem(at: url, to: backup)
    }
}