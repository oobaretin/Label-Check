import Foundation
import StoreKit

@MainActor
final class SubscriptionManager: ObservableObject {
    static let monthlyID = "labelcheck.pro.monthly"
    static let yearlyID = "labelcheck.pro.yearly"
    static let allIDs: Set<String> = [monthlyID, yearlyID]

    @Published private(set) var isPro = false
    @Published private(set) var products: [Product] = []
    @Published private(set) var purchaseInFlight = false

    private var updates: Task<Void, Never>?

    init() {
        updates = listenForTransactions()
    }

    deinit {
        updates?.cancel()
    }

    func refresh() async {
        do {
            products = try await Product.products(for: Array(Self.allIDs))
                .sorted { $0.price < $1.price }
            await updateEntitlements()
        } catch {
            products = []
        }
    }

    func purchase(_ product: Product) async throws {
        purchaseInFlight = true
        defer { purchaseInFlight = false }
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await transaction.finish()
            await updateEntitlements()
        case .userCancelled, .pending:
            break
        @unknown default:
            break
        }
    }

    func restore() async {
        try? await AppStore.sync()
        await updateEntitlements()
    }

    private func updateEntitlements() async {
        var active = false
        for await result in Transaction.currentEntitlements {
            guard let transaction = try? checkVerified(result) else { continue }
            if Self.allIDs.contains(transaction.productID) {
                active = true
            }
        }
        isPro = active
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard let self else { continue }
                if let transaction = try? Self.verify(result) {
                    await transaction.finish()
                    await self.updateEntitlements()
                }
            }
        }
    }

    private nonisolated func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        try Self.verify(result)
    }

    private nonisolated static func verify<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
}

enum StoreError: Error {
    case failedVerification
}