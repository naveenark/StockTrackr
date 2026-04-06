// MARK: - Color+Extensions -

import SwiftUI

extension Color {
    static let priceUp = Color("priceUp")
    static let priceDown = Color("priceDown")
    static let priceUnchanged = Color("priceUnchanged")

    static let statusConnected = Color("statusConnected")
    static let statusDisconnected = Color("statusDisconnected")
    static let statusConnecting = Color("statusConnecting")

    // MARK: - Methods -

    static func forPriceDirection(_ direction: PriceDirection) -> Color {
        switch direction {
        case .increase:
            Color.priceUp
        case .decrease:
            Color.priceDown
        case .unchanged:
            Color.priceUnchanged
        }
    }

    static func forConnectionStatus(_ status: ConnectionStatus) -> Color {
        switch status {
        case .connected:
            Color.statusConnected
        case .disconnected:
            Color.statusDisconnected
        case .connecting:
            Color.statusConnecting
        }
    }
}
