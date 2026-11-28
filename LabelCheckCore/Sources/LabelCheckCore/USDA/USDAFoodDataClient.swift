import Foundation

public enum USDAClientError: Error, Equatable {
    case missingAPIKey
    case noResults
}

/// Optional enrichment when Open Food Facts lacks ingredient detail. Respects simple in-memory cache + minimum delay.
public actor USDAFoodDataClient {
    private let http: HTTPClient
    private let apiKey: String?
    private var cache: [String: USDASearchHit] = [:]
    private var lastRequestAt: Date?
    private let minInterval: TimeInterval = 0.35

    public init(apiKey: String? = nil, http: HTTPClient = HTTPClient(userAgent: HTTPClient.openFoodFactsUserAgent)) {
        self.apiKey = apiKey
        self.http = http
    }

    public struct USDASearchHit: Sendable, Equatable {
        public let description: String
        public let fdcId: Int
        public let ingredients: String?
    }

    public func searchIngredients(query: String) async throws -> USDASearchHit? {
        let key = query.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { return nil }
        if let cached = cache[key] { return cached }

        guard let apiKey, !apiKey.isEmpty else {
            throw USDAClientError.missingAPIKey
        }

        await throttle()

        var components = URLComponents(string: "https://api.nal.usda.gov/fdc/v1/foods/search")!
        components.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "pageSize", value: "5"),
            URLQueryItem(name: "dataType", value: "Branded,Survey (FNDDS),Foundation")
        ]
        guard let url = components.url else { return nil }

        let data = try await http.getData(from: url)
        let decoded = try JSONDecoder().decode(USDASearchResponse.self, from: data)
        guard let first = decoded.foods?.first else {
            throw USDAClientError.noResults
        }

        let hit = USDASearchHit(
            description: first.description,
            fdcId: first.fdcId,
            ingredients: first.ingredients
        )
        cache[key] = hit
        return hit
    }

    public func enrichIfNeeded(_ product: ScannedProduct) async -> ScannedProduct {
        let needsIngredients = (product.ingredientsText ?? "").count < 20 && product.ingredients.isEmpty
        guard needsIngredients else { return product }

        let query = [product.brand, product.name].compactMap { $0 }.joined(separator: " ")
        guard !query.isEmpty else { return product }

        do {
            guard let hit = try await searchIngredients(query: query),
                  let text = hit.ingredients, !text.isEmpty else {
                return product
            }
            let ingredients = text
                .split(separator: ",")
                .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            let scorer = ProcessingScorer()
            let score = scorer.score(
                novaGroup: product.novaGroup,
                ingredients: ingredients,
                ingredientsText: text
            )
            return ScannedProduct(
                barcode: product.barcode,
                name: product.name,
                brand: product.brand,
                imageURL: product.imageURL,
                ingredientsText: text,
                ingredients: ingredients,
                novaGroup: product.novaGroup,
                nutriments: product.nutriments,
                processingScore: score,
                source: .merged,
                savedAt: product.savedAt
            )
        } catch {
            return product
        }
    }

    private func throttle() async {
        if let last = lastRequestAt {
            let elapsed = Date().timeIntervalSince(last)
            if elapsed < minInterval {
                try? await Task.sleep(nanoseconds: UInt64((minInterval - elapsed) * 1_000_000_000))
            }
        }
        lastRequestAt = Date()
    }
}

private struct USDASearchResponse: Decodable {
    let foods: [USDAFood]?
}

private struct USDAFood: Decodable {
    let fdcId: Int
    let description: String
    let ingredients: String?
}