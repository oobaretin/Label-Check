import Foundation
import Observation
import SwiftUI
import LabelCheckCore

@Observable
@MainActor
final class PantryViewModel {
    private let pantry: PantryStore

    private(set) var items: [ScannedProduct] = []
    private(set) var scanHistory: [ScannedProduct] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    var isPro = false

    var undoProduct: ScannedProduct?
    private var undoTask: Task<Void, Never>?

    var showsEmpty: Bool {
        !isLoading && errorMessage == nil && items.isEmpty
    }

    var showsUndo: Bool { undoProduct != nil }

    var freeCap: Int { PantryStore.freeCap }

    init(pantry: PantryStore) {
        self.pantry = pantry
    }

    func load(isPro: Bool) {
        self.isPro = isPro
        errorMessage = nil
        isLoading = items.isEmpty

        pantry.reload()
        items = pantry.items
        scanHistory = pantry.scanHistory
        isLoading = false
    }

    func delete(product: ScannedProduct) {
        pantry.remove(barcode: product.barcode)
        undoProduct = product
        scheduleUndoExpiry(for: product.barcode)
        withAnimation(LCAnimation.preferred(LCAnimation.snappy, reduceMotion: LCMotion.reduceMotion)) {
            load(isPro: isPro)
        }
    }

    func delete(at offsets: IndexSet) {
        guard !offsets.isEmpty else { return }
        for index in offsets {
            delete(product: items[index])
        }
    }

    func undoDelete() {
        guard let product = undoProduct else { return }
        do {
            try pantry.save(product, isPro: isPro)
            undoProduct = nil
            undoTask?.cancel()
            withAnimation(LCAnimation.preferred(LCAnimation.snappy, reduceMotion: LCMotion.reduceMotion)) {
                load(isPro: isPro)
            }
            LCHaptics.light()
        } catch {
            errorMessage = error.localizedDescription
            LCHaptics.warning()
        }
    }

    func dismissUndo() {
        undoProduct = nil
        undoTask?.cancel()
    }

    func retry() {
        load(isPro: isPro)
    }

    private func scheduleUndoExpiry(for barcode: String) {
        undoTask?.cancel()
        undoTask = Task {
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled, undoProduct?.barcode == barcode else { return }
            undoProduct = nil
        }
    }
}