import Foundation
import SwiftData
import LabelCheckCore

@MainActor
final class PantryRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func pantryItems() -> [ScannedProduct] {
        var descriptor = FetchDescriptor<PantryItem>(
            sortBy: [SortDescriptor(\.sortOrder, order: .forward)]
        )
        descriptor.fetchLimit = 500
        guard let rows = try? context.fetch(descriptor) else { return [] }
        return rows.compactMap { row in try? ProductPayload.decode(row.payload) }
    }

    func scanHistory() -> [ScannedProduct] {
        var descriptor = FetchDescriptor<ScanHistoryEntry>(
            sortBy: [SortDescriptor(\.scannedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 200
        guard let rows = try? context.fetch(descriptor) else { return [] }
        return rows.compactMap { row in try? ProductPayload.decode(row.payload) }
    }

    func save(_ product: ScannedProduct, isPro: Bool, freeCap: Int) throws {
        let current = pantryItems()
        if let _ = current.firstIndex(where: { $0.barcode == product.barcode }) {
            try upsertPantry(product)
        } else {
            guard isPro || current.count < freeCap else {
                throw PantryError.limitReached
            }
            try upsertPantry(product, insertAtFront: true)
        }
        try context.save()
    }

    func remove(barcode: String) {
        let descriptor = FetchDescriptor<PantryItem>(
            predicate: #Predicate { $0.barcode == barcode }
        )
        if let items = try? context.fetch(descriptor) {
            items.forEach { context.delete($0) }
        }
        reindexSortOrders()
        try? context.save()
    }

    func recordScan(_ product: ScannedProduct, isPro: Bool) {
        guard isPro else { return }
        if let existing = try? context.fetch(FetchDescriptor<ScanHistoryEntry>(
            predicate: #Predicate { $0.barcode == product.barcode }
        )).first {
            context.delete(existing)
        }
        guard let data = try? ProductPayload.encode(product) else { return }
        context.insert(ScanHistoryEntry(
            barcode: product.barcode,
            scannedAt: Date(),
            payload: data
        ))
        trimHistory()
        try? context.save()
    }

    private func upsertPantry(_ product: ScannedProduct, insertAtFront: Bool = false) throws {
        guard let data = try? ProductPayload.encode(product) else { return }
        let barcode = product.barcode
        let descriptor = FetchDescriptor<PantryItem>(
            predicate: #Predicate { $0.barcode == barcode }
        )
        if let existing = try context.fetch(descriptor).first {
            existing.payload = data
            existing.savedAt = product.savedAt
            if insertAtFront {
                existing.sortOrder = (minSortOrder() ?? 0) - 1
            }
        } else {
            let order = insertAtFront ? (minSortOrder() ?? 0) - 1 : (maxSortOrder() ?? -1) + 1
            context.insert(PantryItem(
                barcode: product.barcode,
                savedAt: product.savedAt,
                sortOrder: order,
                payload: data
            ))
        }
        reindexSortOrders()
    }

    private func minSortOrder() -> Int? {
        var d = FetchDescriptor<PantryItem>(sortBy: [SortDescriptor(\.sortOrder)])
        d.fetchLimit = 1
        return try? context.fetch(d).first?.sortOrder
    }

    private func maxSortOrder() -> Int? {
        var d = FetchDescriptor<PantryItem>(sortBy: [SortDescriptor(\.sortOrder, order: .reverse)])
        d.fetchLimit = 1
        return try? context.fetch(d).first?.sortOrder
    }

    private func reindexSortOrders() {
        var descriptor = FetchDescriptor<PantryItem>(
            sortBy: [SortDescriptor(\.sortOrder, order: .forward)]
        )
        guard let items = try? context.fetch(descriptor) else { return }
        for (index, item) in items.enumerated() {
            item.sortOrder = index
        }
    }

    private func trimHistory() {
        var descriptor = FetchDescriptor<ScanHistoryEntry>(
            sortBy: [SortDescriptor(\.scannedAt, order: .reverse)]
        )
        guard let all = try? context.fetch(descriptor), all.count > 200 else { return }
        for entry in all.dropFirst(200) {
            context.delete(entry)
        }
    }
}