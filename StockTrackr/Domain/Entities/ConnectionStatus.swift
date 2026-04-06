// MARK: - ConnectionStatus -

import Foundation

enum ConnectionStatus: Equatable, Sendable {
    case connected
    case disconnected
    case connecting

    // MARK: - Properties -

    var displayText: String {
        switch self {
        case .connected:
            .localizable(.connectionStatusConnected)
        case .disconnected:
            .localizable(.connectionStatusDisconnected)
        case .connecting:
            .localizable(.connectionStatusConnecting)
        }
    }

    var icon: String {
        switch self {
        case .connected:
            "wifi"
        case .disconnected:
            "wifi.slash"
        case .connecting:
            "wifi.exclamationmark"
        }
    }
}
