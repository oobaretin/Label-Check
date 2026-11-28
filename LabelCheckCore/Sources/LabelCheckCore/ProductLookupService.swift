import Foundation

public struct ProductLookupService: Sendable {
    private let off: OpenFoodFactsClient
    private let usda: USDAFoodDataClient

    public init(off: OpenFoodFactsClient = OpenFoodFactsClient(), usdaAPIKey: String? = nil) {
        self.off = off
        self.usda = USDAFoodDataClient(apiKey: usdaAPIKey)
    }

    public func lookup(barcode: String, enrichWithUSDA: Bool) async throws -> ScannedProduct {
        var product = try await off.fetchProduct(barcode: barcode)
        if enrichWithUSDA {
            product = await usda.enrichIfNeeded(product)
        }
        return product
    }
}