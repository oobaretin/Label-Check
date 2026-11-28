import Foundation
import SwiftData

@Model
final class PantryItem {
    @Attribute(.unique) var barcode: String
    var savedAt: Date
    var sortOrder: Int
    var payload: Data

    init(barcode: String, savedAt: Date, sortOrder: Int, payload: Data) {
        self.barcode = barcode
        self.savedAt = savedAt
        self.sortOrder = sortOrder
        self.payload = payload
    }
}

@Model
final class ScanHistoryEntry {
    var id: UUID
    var barcode: String
    var scannedAt: Date
    var payload: Data

    init(id: UUID = UUID(), barcode: String, scannedAt: Date, payload: Data) {
        self.id = id
        self.barcode = barcode
        self.scannedAt = scannedAt
        self.payload = payload
    }
}

@Model
final class FlaggedIngredient {
    var id: UUID
    /// Lowercased, trimmed — uniqueness for duplicate detection.
    @Attribute(.unique) var normalized: String
    var text: String
    var createdAt: Date

    init(id: UUID = UUID(), text: String, createdAt: Date = Date()) {
        self.id = id
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        self.text = trimmed
        self.normalized = trimmed.lowercased()
        self.createdAt = createdAt
    }
}