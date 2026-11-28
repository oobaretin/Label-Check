import XCTest
@testable import LabelCheckCore

final class ProcessingScorerTests: XCTestCase {
    private let scorer = ProcessingScorer()

    func testNOVA1LowScore() {
        let result = scorer.score(
            novaGroup: 1,
            ingredients: ["oats", "water", "salt"],
            ingredientsText: nil
        )
        XCTAssertLessThan(result.score, 30)
        XCTAssertEqual(result.band, .minimal)
    }

    func testNOVA4HighScore() {
        let result = scorer.score(
            novaGroup: 4,
            ingredients: [
                "corn syrup",
                "high fructose corn syrup",
                "artificial flavor",
                "red 40",
                "sodium benzoate"
            ],
            ingredientsText: nil
        )
        XCTAssertGreaterThan(result.score, 70)
        XCTAssertEqual(result.band, .ultra)
    }

    func testIngredientCountIncreasesScore() {
        let few = scorer.score(novaGroup: 3, ingredients: ["flour", "water"], ingredientsText: nil)
        let many = scorer.score(
            novaGroup: 3,
            ingredients: (1 ... 18).map { "ingredient\($0)" },
            ingredientsText: nil
        )
        XCTAssertGreaterThan(many.score, few.score)
    }

    func testParsesIngredientsTextWhenListEmpty() {
        let result = scorer.score(
            novaGroup: nil,
            ingredients: [],
            ingredientsText: "water, salt, sugar, maltodextrin, artificial flavor"
        )
        XCTAssertFalse(result.factors.isEmpty)
        XCTAssertGreaterThan(result.score, 25)
    }

    func testBetterSwapTipsForUltra() {
        let result = scorer.score(novaGroup: 4, ingredients: (1 ... 15).map { "item\($0)" }, ingredientsText: nil)
        let tips = scorer.betterSwapTips(for: result, ingredients: (1 ... 15).map { "item\($0)" })
        XCTAssertFalse(tips.isEmpty)
        XCTAssertTrue(tips.contains { $0.title.contains("Fewer") || $0.title.contains("Simpler") })
    }
}