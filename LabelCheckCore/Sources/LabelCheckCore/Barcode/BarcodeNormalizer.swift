import Foundation

public enum BarcodeNormalizer: Sendable {
    /// Strips non-digits and left-pads UPC-A to 12 digits when 11 digits provided (typical OFF pattern).
    public static func normalize(_ raw: String) -> String {
        let digits = raw.filter(\.isNumber)
        if digits.count == 11 {
            return "0" + digits
        }
        if digits.count == 13, digits.hasPrefix("0") {
            return String(digits.dropFirst())
        }
        return digits
    }

    public static func isPlausible(_ barcode: String) -> Bool {
        let digits = barcode.filter(\.isNumber)
        guard (8 ... 14).contains(digits.count) else { return false }
        return digits == barcode
    }
}