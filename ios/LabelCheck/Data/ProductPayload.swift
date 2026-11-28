import Foundation
import LabelCheckCore

enum ProductPayload {
    private static let encoder = JSONEncoder()
    private static let decoder = JSONDecoder()

    static func encode(_ product: ScannedProduct) throws -> Data {
        try encoder.encode(product)
    }

    static func decode(_ data: Data) throws -> ScannedProduct {
        try decoder.decode(ScannedProduct.self, from: data)
    }
}