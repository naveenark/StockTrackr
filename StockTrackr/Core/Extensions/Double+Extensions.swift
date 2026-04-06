// MARK: - Double+Extensions -

import Foundation

extension Double {
    // MARK: - Formatting -

    var formattedPrice: String {
        String(format: "$%.2f", self)
    }

    var formattedChange: String {
        let sign = self >= 0 ? "+" : ""
        return String(format: "%@%.2f", sign, self)
    }

    var formattedPercentage: String {
        let sign = self >= 0 ? "+" : ""
        return String(format: "%@%.2f%%", sign, self)
    }
}
