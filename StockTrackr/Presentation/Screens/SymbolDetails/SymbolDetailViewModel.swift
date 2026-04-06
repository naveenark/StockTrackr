// MARK: - SymbolDetailViewModel -

import Combine
import Foundation

@MainActor
final class SymbolDetailViewModel: ObservableObject {
    // MARK: - Published Properties -

    @Published private(set) var stock: Stock

    // MARK: - Private Properties -

    private let observePriceUpdatesUseCase: ObservePriceUpdatesUseCaseProtocol
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization -

    init(
        stock: Stock,
        observePriceUpdatesUseCase: ObservePriceUpdatesUseCaseProtocol
    ) {
        self.stock = stock
        self.observePriceUpdatesUseCase = observePriceUpdatesUseCase

        setupBindings()
    }

    // MARK: - Private Methods -

    private func setupBindings() {
        observePriceUpdatesUseCase.execute()
            .filter { [weak self] update in
                update.symbol == self?.stock.symbol
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] update in
                self?.handlePriceUpdate(update)
            }
            .store(in: &cancellables)
    }

    private func handlePriceUpdate(_ update: PriceUpdate) {
        stock.previousPrice = stock.currentPrice
        stock.currentPrice = update.price
    }
}
