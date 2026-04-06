// MARK: - SymbolsListViewModel -

import Combine
import Foundation

@MainActor
final class SymbolsListViewModel: ObservableObject {
    // MARK: - Published Properties -

    @Published private(set) var stocks: [Stock] = []
    @Published private(set) var connectionStatus: ConnectionStatus = .disconnected
    @Published var sortOption: SortOption = .byPrice
    @Published var isConnected: Bool = false

    // MARK: - Computed Properties -

    var sortedStocks: [Stock] {
        switch sortOption {
        case .byPrice:
            stocks.sorted { $0.currentPrice > $1.currentPrice }
        case .byPriceChange:
            stocks.sorted { $0.priceChange > $1.priceChange }
        }
    }

    var connectionButtonTitle: String {
        isConnected
            ? .localizable(.connectionButtonStop)
            : .localizable(.connectionButtonStart)
    }

    // MARK: - Private Properties -

    private let getStocksUseCase: GetStocksUseCaseProtocol
    private let observePriceUpdatesUseCase: ObservePriceUpdatesUseCaseProtocol
    private let manageConnectionUseCase: ManageConnectionUseCaseProtocol
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization -

    init(
        getStocksUseCase: GetStocksUseCaseProtocol,
        observePriceUpdatesUseCase: ObservePriceUpdatesUseCaseProtocol,
        manageConnectionUseCase: ManageConnectionUseCaseProtocol
    ) {
        self.getStocksUseCase = getStocksUseCase
        self.observePriceUpdatesUseCase = observePriceUpdatesUseCase
        self.manageConnectionUseCase = manageConnectionUseCase

        setupBindings()
        loadStocks()
    }

    // MARK: - Public Methods -

    func toggleConnection() {
        if isConnected {
            manageConnectionUseCase.disconnect()
        } else {
            manageConnectionUseCase.connect()
        }
    }

    func stock(for id: String) -> Stock? {
        stocks.first { $0.id == id }
    }

    // MARK: - Private Methods -

    private func loadStocks() {
        stocks = getStocksUseCase.execute()
    }

    private func setupBindings() {
        observePriceUpdatesUseCase.execute()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] update in
                self?.handlePriceUpdate(update)
            }
            .store(in: &cancellables)

        manageConnectionUseCase.connectionStatus
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                self?.connectionStatus = status
                self?.isConnected = status == .connected
            }
            .store(in: &cancellables)
    }

    private func handlePriceUpdate(_ update: PriceUpdate) {
        guard let index = stocks.firstIndex(where: { $0.symbol == update.symbol }) else {
            return
        }

        var updatedStock = stocks[index]
        updatedStock.previousPrice = updatedStock.currentPrice
        updatedStock.currentPrice = update.price
        stocks[index] = updatedStock
    }
}
