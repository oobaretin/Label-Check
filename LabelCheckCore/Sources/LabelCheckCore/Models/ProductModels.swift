import Foundation

public struct ScannedProduct: Codable, Equatable, Hashable, Identifiable, Sendable {
    public let id: String
    public let barcode: String
    public let name: String
    public let brand: String?
    public let imageURL: URL?
    public let ingredientsText: String?
    public let ingredients: [String]
    public let novaGroup: Int?
    public let nutriments: ProductNutriments?
    public let processingScore: ProcessingScoreResult
    public let source: ProductDataSource
    public let savedAt: Date

    public init(
        barcode: String,
        name: String,
        brand: String?,
        imageURL: URL?,
        ingredientsText: String?,
        ingredients: [String],
        novaGroup: Int?,
        nutriments: ProductNutriments?,
        processingScore: ProcessingScoreResult,
        source: ProductDataSource,
        savedAt: Date = Date()
    ) {
        self.id = barcode
        self.barcode = barcode
        self.name = name
        self.brand = brand
        self.imageURL = imageURL
        self.ingredientsText = ingredientsText
        self.ingredients = ingredients
        self.novaGroup = novaGroup
        self.nutriments = nutriments
        self.processingScore = processingScore
        self.source = source
        self.savedAt = savedAt
    }
}

public enum ProductDataSource: String, Codable, Hashable, Sendable {
    case openFoodFacts
    case usdaEnrichment
    case merged
}

public struct ProductNutriments: Codable, Equatable, Hashable, Sendable {
    public let energyKcalPer100g: Double?
    public let fatPer100g: Double?
    public let sugarsPer100g: Double?
    public let saltPer100g: Double?
    public let fiberPer100g: Double?
    public let proteinsPer100g: Double?

    public init(
        energyKcalPer100g: Double?,
        fatPer100g: Double?,
        sugarsPer100g: Double?,
        saltPer100g: Double?,
        fiberPer100g: Double?,
        proteinsPer100g: Double?
    ) {
        self.energyKcalPer100g = energyKcalPer100g
        self.fatPer100g = fatPer100g
        self.sugarsPer100g = sugarsPer100g
        self.saltPer100g = saltPer100g
        self.fiberPer100g = fiberPer100g
        self.proteinsPer100g = proteinsPer100g
    }
}

public struct ProcessingScoreResult: Codable, Equatable, Hashable, Sendable {
  public enum Band: String, Codable, Hashable, Sendable {
    case minimal
    case moderate
    case heavy
    case ultra

    public var displayTitle: String {
      switch self {
      case .minimal: return "Minimally processed"
      case .moderate: return "Moderately processed"
      case .heavy: return "Heavily processed"
      case .ultra: return "Ultra-processed"
      }
    }
  }

    public let score: Int
    public let band: Band
    public let summary: String
    public let factors: [String]

    public init(score: Int, band: Band, summary: String, factors: [String]) {
        self.score = score
        self.band = band
        self.summary = summary
        self.factors = factors
    }
}

public struct BetterSwapTip: Sendable, Equatable {
    public let title: String
    public let body: String

    public init(title: String, body: String) {
        self.title = title
        self.body = body
    }
}