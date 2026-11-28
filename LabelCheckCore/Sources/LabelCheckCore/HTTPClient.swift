import Foundation

public enum LabelCheckHTTPError: Error, Equatable {
    case invalidURL
    case httpStatus(Int)
    case decodingFailed
    case rateLimited
    case noData
}

public struct HTTPClient: Sendable {
    public static let openFoodFactsUserAgent = "LabelCheck/1.0 (iOS; https://github.com/labelcheck/labelcheck; support@labelcheck.app)"

    private let session: URLSession
    private let userAgent: String

    public init(userAgent: String = HTTPClient.openFoodFactsUserAgent, session: URLSession = .shared) {
        self.userAgent = userAgent
        self.session = session
    }

    public func getData(from url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 30

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw LabelCheckHTTPError.noData
        }
        if http.statusCode == 429 {
            throw LabelCheckHTTPError.rateLimited
        }
        guard (200 ... 299).contains(http.statusCode) else {
            throw LabelCheckHTTPError.httpStatus(http.statusCode)
        }
        return data
    }
}