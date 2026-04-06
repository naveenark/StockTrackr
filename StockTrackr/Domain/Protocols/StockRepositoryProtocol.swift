// MARK: - StockRepositoryProtocol -

import Combine
import Foundation

@MainActor
protocol StockRepositoryProtocol {
    // MARK: - Properties -

    var priceUpdates: AnyPublisher<PriceUpdate, Never> { get }
    var connectionStatus: AnyPublisher<ConnectionStatus, Never> { get }

    // MARK: - Methods -

    func getStocks() -> [Stock]
    func connect()
    func disconnect()
}
