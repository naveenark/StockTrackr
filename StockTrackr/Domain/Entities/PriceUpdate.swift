// MARK: - PriceUpdate -

import Foundation

struct PriceUpdate: Codable, Equatable, Sendable {
    // MARK: - Properties -

    let symbol: String
    let price: Double
    let timestamp: Date

    // MARK: - CodingKeys -

    enum CodingKeys: String, CodingKey {
        case symbol
        case price
        case timestamp
    }
}
