// MARK: - GetStocksUseCase -

import Foundation

@MainActor
protocol GetStocksUseCaseProtocol {
    func execute() -> [Stock]
}

// MARK: - GetStocksUseCase -

@MainActor
final class GetStocksUseCase: GetStocksUseCaseProtocol {
    // MARK: - Properties -

    private let repository: StockRepositoryProtocol

    // MARK: - Initialization -

    init(repository: StockRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - Methods -

    func execute() -> [Stock] {
        repository.getStocks()
    }
}
