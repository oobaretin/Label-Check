import Foundation
import SwiftData
import LabelCheckCore

@MainActor
final class PantryStore: ObservableObject {
    static let freeCap = 15

    @Published private(set) var items: [ScannedProduct] = []
    @Published private(set) var scanHistory: [ScannedProduct] = []

    private let repository: PantryRepository

    init(modelContext: ModelContext) {
        repository = PantryRepository(context: modelContext)
        LegacyPantryMigration.migrateIfNeeded(context: modelContext)
        reload()
    }

    func canSave(isPro: Bool) -> Bool {
        isPro || items.count < Self.freeCap
    }

    func save(_ product: ScannedProduct, isPro: Bool) throws {
        try repository.save(product, isPro: isPro, freeCap: Self.freeCap)
        reload()
    }

    func remove(barcode: String) {
        repository.remove(barcode: barcode)
        reload()
    }

    func recordScan(_ product: ScannedProduct, isPro: Bool) {
        repository.recordScan(product, isPro: isPro)
        reload()
    }

    func reload() {
        items = repository.pantryItems()
        scanHistory = repository.scanHistory()
    }
}

enum PantryError: LocalizedError {
    case limitReached

    var errorDescription: String? {
        switch self {
        case .limitReached:
            return "Free shelf holds up to \(PantryStore.freeCap) items. Upgrade to Pro for unlimited saves."
        }
    }
}