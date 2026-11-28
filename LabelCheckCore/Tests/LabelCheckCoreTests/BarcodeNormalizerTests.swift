import XCTest
@testable import LabelCheckCore

final class BarcodeNormalizerTests: XCTestCase {
    func testPads11DigitUPC() {
        XCTAssertEqual(BarcodeNormalizer.normalize("036000291452"), "036000291452")
        XCTAssertEqual(BarcodeNormalizer.normalize("36000291452"), "036000291452")
    }

    func testStripsNonDigits() {
        XCTAssertEqual(BarcodeNormalizer.normalize("0360-0029-1452"), "036000291452")
    }

    func testPlausibleLengths() {
        XCTAssertTrue(BarcodeNormalizer.isPlausible("036000291452"))
        XCTAssertFalse(BarcodeNormalizer.isPlausible("123"))
    }
}