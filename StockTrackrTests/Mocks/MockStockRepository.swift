// MARK: - MockStockRepository -

import Combine
import Foundation
@testable import StockTrackr

@MainActor
final class MockStockRepository: StockRepositoryProtocol {
    // MARK: - Properties -

    private let priceUpdateSubject = PassthroughSubject<PriceUpdate, Never>()
    private let connectionStatusSubject = CurrentValueSubject<ConnectionStatus, Never>(.disconnected)

    var priceUpdates: AnyPublisher<PriceUpdate, Never> {
        priceUpdateSubject.eraseToAnyPublisher()
    }

    var connectionStatus: AnyPublisher<ConnectionStatus, Never> {
        connectionStatusSubject.eraseToAnyPublisher()
    }

    // MARK: - Tracking Properties -

    private(set) var connectCalled = false
    private(set) var disconnectCalled = false

    // MARK: - StockRepositoryProtocol -

    var mockStocks: [Stock] = []

    func getStocks() -> [Stock] {
        var mockStocks: [Stock] = [Stock(
            symbol: "AAPL",
            name: "Apple Inc.",
            currentPrice: 178.50,
            previousPrice: 175.25,
            description: "Apple Inc."
        )]
        mockStocks.append(
            Stock(
                symbol: "GOOGL",
                name: "Alphabet Inc.",
                currentPrice: 141.25,
                previousPrice: 142.00,
                description: "Alphabet Inc."
            )
        )
        return mockStocks
    }

    func connect() {
        connectCalled = true
        connectionStatusSubject.send(.connected)
    }

    func disconnect() {
        disconnectCalled = true
        connectionStatusSubject.send(.disconnected)
    }

    // MARK: - Test Helpers -

    func simulatePriceUpdate(_ update: PriceUpdate) {
        priceUpdateSubject.send(update)
    }

    func simulateConnectionStatus(_ status: ConnectionStatus) {
        connectionStatusSubject.send(status)
    }

    func reset() {
        connectCalled = false
        disconnectCalled = false
        connectionStatusSubject.send(.disconnected)
    }
}
