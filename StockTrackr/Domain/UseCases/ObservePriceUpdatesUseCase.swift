// MARK: - ObservePriceUpdatesUseCase -

import Combine
import Foundation

@MainActor
protocol ObservePriceUpdatesUseCaseProtocol {
    func execute() -> AnyPublisher<PriceUpdate, Never>
}

// MARK: - ObservePriceUpdatesUseCase -

@MainActor
final class ObservePriceUpdatesUseCase: ObservePriceUpdatesUseCaseProtocol {
    // MARK: - Properties -

    private let repository: StockRepositoryProtocol

    // MARK: - Initialization -

    init(repository: StockRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - Methods -

    func execute() -> AnyPublisher<PriceUpdate, Never> {
        repository.priceUpdates
    }
}
