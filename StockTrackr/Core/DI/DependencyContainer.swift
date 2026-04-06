// MARK: - DependencyContainer -

import Foundation

@MainActor
final class DependencyContainer {
    // MARK: - Shared Instance -

    static let shared = DependencyContainer()

    // MARK: - Services -

    // Resolved: Redundant closure bodies removed
    private lazy var webSocketService: WebSocketServiceProtocol = WebSocketService(
        networkMonitor: NetworkMonitor.shared
    )

    private lazy var stockDataSource: StockDataSourceProtocol = StockDataSource()

    // MARK: - Repositories -

    private lazy var stockRepository: StockRepositoryProtocol = StockRepository(
        webSocketService: webSocketService,
        dataSource: stockDataSource
    )

    // MARK: - Use Cases -

    func makeGetStocksUseCase() -> GetStocksUseCaseProtocol {
        GetStocksUseCase(repository: stockRepository)
    }

    func makeObservePriceUpdatesUseCase() -> ObservePriceUpdatesUseCaseProtocol {
        ObservePriceUpdatesUseCase(repository: stockRepository)
    }

    func makeManageConnectionUseCase() -> ManageConnectionUseCaseProtocol {
        ManageConnectionUseCase(repository: stockRepository)
    }

    // MARK: - ViewModels -

    func makeSymbolsListViewModel() -> SymbolsListViewModel {
        SymbolsListViewModel(
            getStocksUseCase: makeGetStocksUseCase(),
            observePriceUpdatesUseCase: makeObservePriceUpdatesUseCase(),
            manageConnectionUseCase: makeManageConnectionUseCase()
        )
    }

    func makeSymbolDetailViewModel(stock: Stock) -> SymbolDetailViewModel {
        SymbolDetailViewModel(
            stock: stock,
            observePriceUpdatesUseCase: makeObservePriceUpdatesUseCase()
        )
    }

    // MARK: - Initialization -

    private init() {}
}
