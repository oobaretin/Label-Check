import Foundation
import LabelCheckCore

enum ProductShareFormatter {
    static func text(for product: ScannedProduct) -> String {
        var lines: [String] = []
        lines.append("\(product.name)")
        if let brand = product.brand { lines.append("Brand: \(brand)") }
        lines.append("Barcode: \(product.barcode)")
        lines.append("Processing score: \(product.processingScore.score)/100 — \(product.processingScore.band.displayTitle)")
        lines.append(product.processingScore.summary)
        lines.append("")
        lines.append("Data: Open Food Facts (informational only, not medical advice).")
        return lines.joined(separator: "\n")
    }
}