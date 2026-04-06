// MARK: - WebSocketServiceProtocol -

import Combine
import Foundation

@MainActor
protocol WebSocketServiceProtocol: AnyObject {
    // MARK: - Properties -

    var messagePublisher: AnyPublisher<String, Never> { get }
    var connectionStatusPublisher: AnyPublisher<ConnectionStatus, Never> { get }

    // MARK: - Methods -

    func connect()
    func disconnect()
    func send(message: String)
}
