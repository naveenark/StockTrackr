// MARK: - Stock -

import Foundation

struct Stock: Identifiable, Equatable, Sendable, Codable {
    // MARK: - Properties -

    var id: String { symbol }
    let symbol: String
    let name: String
    var currentPrice: Double
    var previousPrice: Double
    let description: String

    // MARK: - Computed Properties -

    var priceChange: Double {
        currentPrice - previousPrice
    }

    var priceChangePercentage: Double {
        guard previousPrice != 0 else { return 0 }
        return (priceChange / previousPrice) * 100
    }

    var priceDirection: PriceDirection {
        if priceChange > 0 {
            return .increase
        } else if priceChange < 0 {
            return .decrease
        }
        return .unchanged
    }
}

// MARK: - PriceDirection -

enum PriceDirection: Sendable {
    case increase
    case decrease
    case unchanged

    var icon: String {
        switch self {
        case .increase:
            "arrow.up.right"
        case .decrease:
            "arrow.down.right"
        case .unchanged:
            "minus"
        }
    }
}

// MARK: - SortOption -

enum SortOption: String, CaseIterable, Sendable {
    case byPrice
    case byPriceChange

    var localizedName: String {
        switch self {
        case .byPrice:
            .localizable(.sortOptionPrice)
        case .byPriceChange:
            .localizable(.sortOptionPriceChange)
        }
    }
}
