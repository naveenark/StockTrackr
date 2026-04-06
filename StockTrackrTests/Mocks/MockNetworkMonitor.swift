// MARK: - MockNetworkMonitor -

import Combine
import Foundation
@testable import StockTrackr

@MainActor
final class MockNetworkMonitor: NetworkMonitorProtocol {
    // MARK: - Properties -

    private let isConnectedSubject: CurrentValueSubject<Bool, Never>

    var isConnected: Bool {
        isConnectedSubject.value
    }

    var connectionType: ConnectionType

    var isConnectedPublisher: AnyPublisher<Bool, Never> {
        isConnectedSubject.eraseToAnyPublisher()
    }

    // MARK: - Initialization -

    init(
        isConnected: Bool = true,
        connectionType: ConnectionType = .wifi
    ) {
        isConnectedSubject = CurrentValueSubject<Bool, Never>(isConnected)
        self.connectionType = connectionType
    }

    // MARK: - Test Helpers -

    func simulateNetworkConnected() {
        connectionType = .wifi
        isConnectedSubject.send(true)
    }

    func simulateNetworkDisconnected() {
        connectionType = .none
        isConnectedSubject.send(false)
    }

    func simulateConnectionType(_ type: ConnectionType) {
        connectionType = type
        isConnectedSubject.send(type != .none)
    }
}
