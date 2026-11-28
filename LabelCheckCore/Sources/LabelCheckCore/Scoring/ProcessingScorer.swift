import Foundation

public struct ProcessingScorer: Sendable {
    /// Heuristic markers common in ultra-processed US grocery items (informational only).
    private static let additiveMarkers: [String] = [
        "high fructose corn syrup",
        "hfcs",
        "maltodextrin",
        "sodium benzoate",
        "potassium sorbate",
        "artificial flavor",
        "artificial color",
        "red 40",
        "yellow 5",
        "blue 1",
        "monosodium glutamate",
        "msg",
        "hydrogenated",
        "partially hydrogenated",
        "carrageenan",
        "sodium nitrite",
        "tbhq",
        "bht",
        "bha",
        "propylene glycol",
        "acesulfame",
        "aspartame",
        "sucralose",
        "polysorbate",
        "xanthan gum",
        "soy lecithin"
    ]

    public init() {}

    public func score(
        novaGroup: Int?,
        ingredients: [String],
        ingredientsText: String?
    ) -> ProcessingScoreResult {
        var points = 0
        var factors: [String] = []

        let nova = novaGroup ?? estimateNOVA(from: ingredients, ingredientsText: ingredientsText)
        switch nova {
        case 1:
            points += 8
            factors.append("NOVA group 1 — unprocessed or minimally processed")
        case 2:
            points += 28
            factors.append("NOVA group 2 — processed culinary ingredients")
        case 3:
            points += 55
            factors.append("NOVA group 3 — processed foods")
        case 4:
            points += 78
            factors.append("NOVA group 4 — ultra-processed")
        default:
            points += 40
            factors.append("NOVA classification unavailable — using ingredient heuristics")
        }

        let count = ingredients.isEmpty ? countIngredients(in: ingredientsText) : ingredients.count
        let countPenalty = min(35, max(0, (count - 5) * 3))
        if countPenalty > 0 {
            points += countPenalty
            factors.append("\(count) listed ingredients (more complexity)")
        }

        let lowered = combinedIngredientText(ingredients: ingredients, ingredientsText: ingredientsText)
        var additiveHits = 0
        for marker in Self.additiveMarkers where lowered.contains(marker) {
            additiveHits += 1
        }
        if additiveHits > 0 {
            let add = min(20, additiveHits * 4)
            points += add
            factors.append("\(additiveHits) common additive/processing marker(s) detected")
        }

        if lowered.contains("enriched") || lowered.contains("fortified") {
            points += 5
            factors.append("Enriched or fortified — often refined base product")
        }

        points = min(100, max(0, points))
        let band = band(for: points, nova: nova)
        let summary = summary(for: band, score: points)

        return ProcessingScoreResult(
            score: points,
            band: band,
            summary: summary,
            factors: factors
        )
    }

    public func betterSwapTips(for result: ProcessingScoreResult, ingredients: [String]) -> [BetterSwapTip] {
        var tips: [BetterSwapTip] = []
        if result.band == .ultra || result.band == .heavy {
            tips.append(BetterSwapTip(
                title: "Fewer ingredients",
                body: "Look for the same category with 5 or fewer recognizable ingredients on the label."
            ))
            tips.append(BetterSwapTip(
                title: "Skip sweeteners & dyes",
                body: "Choose versions without artificial colors, HFCS, or long additive lists."
            ))
        }
        if ingredients.count > 12 {
            tips.append(BetterSwapTip(
                title: "Simpler label",
                body: "Products with shorter ingredient lists tend to be less heavily formulated."
            ))
        }
        if result.score < 35 {
            tips.append(BetterSwapTip(
                title: "You're in good shape",
                body: "This looks relatively simple. Compare brands for sodium and added sugar if you care about those."
            ))
        } else if tips.isEmpty {
            tips.append(BetterSwapTip(
                title: "Whole-food swap",
                body: "Try a less packaged alternative in the same aisle (plain oats vs. sweetened cereal, plain yogurt vs. dessert cups)."
            ))
        }
        return tips
    }

    private func band(for score: Int, nova: Int?) -> ProcessingScoreResult.Band {
        if let nova {
            switch nova {
            case 1: return .minimal
            case 2: return .moderate
            case 3: return .heavy
            case 4: return .ultra
            default: break
            }
        }
        switch score {
        case 0 ..< 25: return .minimal
        case 25 ..< 45: return .moderate
        case 45 ..< 70: return .heavy
        default: return .ultra
        }
    }

    private func summary(for band: ProcessingScoreResult.Band, score: Int) -> String {
        switch band {
        case .minimal:
            return "Score \(score)/100 — closer to whole or simple foods."
        case .moderate:
            return "Score \(score)/100 — some processing; check ingredient order."
        case .heavy:
            return "Score \(score)/100 — notably processed; compare simpler options."
        case .ultra:
            return "Score \(score)/100 — highly formulated; swaps may help."
        }
    }

    private func estimateNOVA(from ingredients: [String], ingredientsText: String?) -> Int {
        let text = combinedIngredientText(ingredients: ingredients, ingredientsText: ingredientsText)
        var ultraSignals = 0
        for marker in Self.additiveMarkers where text.contains(marker) {
            ultraSignals += 1
        }
        let count = ingredients.isEmpty ? countIngredients(in: ingredientsText) : ingredients.count
        if ultraSignals >= 3 || count > 15 { return 4 }
        if ultraSignals >= 1 || count > 8 { return 3 }
        if count > 3 { return 2 }
        return 1
    }

    private func combinedIngredientText(ingredients: [String], ingredientsText: String?) -> String {
        if !ingredients.isEmpty {
            return ingredients.joined(separator: " ").lowercased()
        }
        return (ingredientsText ?? "").lowercased()
    }

    private func countIngredients(in text: String?) -> Int {
        guard let text, !text.isEmpty else { return 0 }
        let parts = text
            .replacingOccurrences(of: ".", with: ",")
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return max(1, parts.count)
    }
}