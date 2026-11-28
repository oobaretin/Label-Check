import Foundation

public enum OpenFoodFactsError: Error, Equatable {
    case productNotFound
    case invalidBarcode
}

public struct OpenFoodFactsClient: Sendable {
    private let http: HTTPClient
    private let baseURL: URL

    public init(
        http: HTTPClient = HTTPClient(),
        baseURL: URL = URL(string: "https://world.openfoodfacts.org")!
    ) {
        self.http = http
        self.baseURL = baseURL
    }

  public func fetchProduct(barcode raw: String) async throws -> ScannedProduct {
        let barcode = BarcodeNormalizer.normalize(raw)
        guard BarcodeNormalizer.isPlausible(barcode) else {
            throw OpenFoodFactsError.invalidBarcode
        }

        let url = baseURL
            .appending(path: "api/v2/product/\(barcode).json")
        let data = try await http.getData(from: url)
        let response = try JSONDecoder().decode(OFFProductResponse.self, from: data)

        guard response.status == 1, let product = response.product else {
            throw OpenFoodFactsError.productNotFound
        }

        let ingredients = parseIngredientsList(product.ingredients)
        let ingredientsText = product.ingredientsText ?? product.ingredientsTextEn
        let imageURL = product.imageFrontURL ?? product.imageURL
        let scorer = ProcessingScorer()
        let score = scorer.score(
            novaGroup: product.novaGroup,
            ingredients: ingredients,
            ingredientsText: ingredientsText
        )

        return ScannedProduct(
            barcode: barcode,
            name: product.displayName,
            brand: product.brand,
            imageURL: imageURL.flatMap { URL(string: $0) },
            ingredientsText: ingredientsText,
            ingredients: ingredients,
            novaGroup: product.novaGroup,
            nutriments: product.nutriments?.toModel(),
            processingScore: score,
            source: .openFoodFacts
        )
    }
}

// MARK: - DTOs

private struct OFFProductResponse: Decodable {
    let status: Int
    let product: OFFProduct?
}

private struct OFFProduct: Decodable {
    let productName: String?
    let productNameEn: String?
    let brands: String?
    let ingredientsText: String?
    let ingredientsTextEn: String?
    let novaGroup: Int?
    let imageFrontURL: String?
    let imageURL: String?
    let ingredients: [OFFIngredient]?
    let nutriments: OFFNutriments?

    enum CodingKeys: String, CodingKey {
        case productName = "product_name"
        case productNameEn = "product_name_en"
        case brands
        case ingredientsText = "ingredients_text"
        case ingredientsTextEn = "ingredients_text_en"
        case novaGroup = "nova_group"
        case imageFrontURL = "image_front_url"
        case imageURL = "image_url"
        case ingredients
        case nutriments
    }

    var displayName: String {
        productName ?? productNameEn ?? brands ?? "Unknown product"
    }

    var brand: String? {
        brands?.split(separator: ",").first.map { String($0).trimmingCharacters(in: .whitespaces) }
    }
}

private struct OFFIngredient: Decodable {
    let text: String?
}

private struct OFFNutriments: Decodable {
    let energyKcal100g: Double?
    let fat100g: Double?
    let sugars100g: Double?
    let salt100g: Double?
    let fiber100g: Double?
    let proteins100g: Double?

    enum CodingKeys: String, CodingKey {
        case energyKcal100g = "energy-kcal_100g"
        case fat100g = "fat_100g"
        case sugars100g = "sugars_100g"
        case salt100g = "salt_100g"
        case fiber100g = "fiber_100g"
        case proteins100g = "proteins_100g"
    }

    func toModel() -> ProductNutriments {
        ProductNutriments(
            energyKcalPer100g: energyKcal100g,
            fatPer100g: fat100g,
            sugarsPer100g: sugars100g,
            saltPer100g: salt100g,
            fiberPer100g: fiber100g,
            proteinsPer100g: proteins100g
        )
    }
}

private func parseIngredientsList(_ items: [OFFIngredient]?) -> [String] {
    guard let items else { return [] }
    return items.compactMap { $0.text?.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
}