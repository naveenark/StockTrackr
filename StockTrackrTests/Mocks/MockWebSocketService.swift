// MARK: - MockWebSocketService -

import Combine
import Foundation
@testable import StockTrackr

@MainActor
final class MockWebSocketService: WebSocketServiceProtocol {
    // MARK: - Properties -

    private let messageSubject = PassthroughSubject<String, Never>()
    private let connectionStatusSubject = CurrentValueSubject<ConnectionStatus, Never>(.disconnected)

    var messagePublisher: AnyPublisher<String, Never> {
        messageSubject.eraseToAnyPublisher()
    }

    var connectionStatusPublisher: AnyPublisher<ConnectionStatus, Never> {
        connectionStatusSubject.eraseToAnyPublisher()
    }

    // MARK: - Tracking Properties -

    private(set) var connectCalled = false
    private(set) var disconnectCalled = false
    private(set) var sentMessages: [String] = []

    // MARK: - WebSocketServiceProtocol -

    func connect() {
        connectCalled = true
        connectionStatusSubject.send(.connecting)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            self?.connectionStatusSubject.send(.connected)
        }
    }

    func disconnect() {
        disconnectCalled = true
        connectionStatusSubject.send(.disconnected)
    }

    func send(message: String) {
        sentMessages.append(message)
        messageSubject.send(message)
    }

    // MARK: - Test Helpers -

    func simulateMessage(_ message: String) {
        messageSubject.send(message)
    }

    func simulateConnectionStatus(_ status: ConnectionStatus) {
        connectionStatusSubject.send(status)
    }

    func reset() {
        connectCalled = false
        disconnectCalled = false
        sentMessages.removeAll()
        connectionStatusSubject.send(.disconnected)
    }
}
