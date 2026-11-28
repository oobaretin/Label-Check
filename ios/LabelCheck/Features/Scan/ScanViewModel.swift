import Foundation
import Observation
import SwiftUI
import LabelCheckCore

@Observable
@MainActor
final class ScanViewModel {
    enum Phase: Equatable {
        case idle
        case loading(barcode: String)
        case error(String)
    }

    var phase: Phase = .idle
    var manualCode = ""
    var showManualEntry = false
    var scannerAvailable = false
    private(set) var lastAttemptedBarcode = ""

    private var lookupTask: Task<ScannedProduct?, Never>?

    var isLoading: Bool {
        if case .loading = phase { return true }
        return false
    }

    var errorMessage: String? {
        if case .error(let message) = phase { return message }
        return nil
    }

    var loadingBarcode: String? {
        if case .loading(let barcode) = phase { return barcode }
        return nil
    }

    var canSubmitManual: Bool {
        manualCode.filter(\.isNumber).count >= 8 && !isLoading
    }

    func refreshScannerAvailability() {
        scannerAvailable = ScannerAvailability.isSupported
    }

  func lookup(
        barcode: String,
        lookup: ProductLookupService,
        enrichWithUSDA: Bool
    ) async -> ScannedProduct? {
        let digits = barcode.filter(\.isNumber)
        guard digits.count >= 8 else {
            phase = .error("Enter at least 8 digits for a UPC or EAN.")
            LCHaptics.warning()
            return nil
        }

        lookupTask?.cancel()
        lastAttemptedBarcode = digits
        phase = .loading(barcode: digits)
        LCHaptics.light()

        let task = Task { @MainActor () -> ScannedProduct? in
            do {
                let result = try await lookup.lookup(barcode: digits, enrichWithUSDA: enrichWithUSDA)
                guard !Task.isCancelled else { return nil }
                phase = .idle
                LCHaptics.success()
                return result
            } catch OpenFoodFactsError.productNotFound {
                phase = .error("Product not found on Open Food Facts. Try another barcode.")
                LCHaptics.warning()
                return nil
            } catch OpenFoodFactsError.invalidBarcode {
                phase = .error("That doesn’t look like a valid barcode.")
                LCHaptics.warning()
                return nil
            } catch is CancellationError {
                return nil
            } catch let urlError as URLError where urlError.code == .notConnectedToInternet {
                phase = .error("You're offline. Check your connection and try again.")
                LCHaptics.warning()
                return nil
            } catch {
                phase = .error(error.localizedDescription)
                LCHaptics.warning()
                return nil
            }
        }
        lookupTask = task
        return await task.value
    }

    func clearError() {
        if case .error = phase {
            phase = .idle
        }
    }

    func setOfflineError() {
        phase = .error("You're offline. Check your connection and try again.")
        LCHaptics.warning()
    }

    func cancelLookup() {
        lookupTask?.cancel()
        lookupTask = nil
        if isLoading {
            phase = .idle
        }
    }
}