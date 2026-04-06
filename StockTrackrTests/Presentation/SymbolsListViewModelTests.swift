// MARK: - SymbolsListViewModelTests -

import Combine
import Foundation
@testable import StockTrackr
import Testing

@Suite("SymbolsListViewModel Tests")
@MainActor
struct SymbolsListViewModelTests {
    // MARK: - Helper -

    private func makeSUT() -> (SymbolsListViewModel, MockStockRepository) {
        let mockRepository = MockStockRepository()
        let getStocksUseCase = GetStocksUseCase(repository: mockRepository)
        let observePriceUpdatesUseCase = ObservePriceUpdatesUseCase(repository: mockRepository)
        let manageConnectionUseCase = ManageConnectionUseCase(repository: mockRepository)

        let viewModel = SymbolsListViewModel(
            getStocksUseCase: getStocksUseCase,
            observePriceUpdatesUseCase: observePriceUpdatesUseCase,
            manageConnectionUseCase: manageConnectionUseCase
        )

        return (viewModel, mockRepository)
    }

    // MARK: - Tests -

    @Test("Init loads stocks from repository")
    func initLoadsStocks() {
        // Given/When
        let (sut, mockRepository) = makeSUT()

        // Then
        #expect(sut.stocks.count == mockRepository.getStocks().count)
    }

    @Test("Sorted stocks by price sorts in descending order")
    func sortedStocksByPriceSortsDescending() {
        // Given
        let (sut, _) = makeSUT()
        sut.sortOption = .byPrice

        // When
        let sorted = sut.sortedStocks

        // Then
        #expect(sorted.first!.currentPrice >= sorted.last!.currentPrice)
    }

    @Test("Sorted stocks by price change sorts in descending order")
    func sortedStocksByPriceChangeSortsDescending() {
        // Given
        let (sut, _) = makeSUT()
        sut.sortOption = .byPriceChange

        // When
        let sorted = sut.sortedStocks

        // Then
        #expect(sorted.first!.priceChange >= sorted.last!.priceChange)
    }

    @Test("Toggle connection when disconnected calls connect")
    func toggleConnectionWhenDisconnectedCallsConnect() {
        // Given
        let (sut, mockRepository) = makeSUT()
        #expect(!sut.isConnected)

        // When
        sut.toggleConnection()

        // Then
        #expect(mockRepository.connectCalled)
    }

    @Test("Toggle connection when connected calls disconnect")
    func toggleConnectionWhenConnectedCallsDisconnect() async {
        // Given
        let (sut, mockRepository) = makeSUT()
        var cancellables = Set<AnyCancellable>()
        var connectedReached = false

        sut.$isConnected
            .dropFirst()
            .sink { isConnected in
                connectedReached = isConnected
            }
            .store(in: &cancellables)

        // When
        mockRepository.simulateConnectionStatus(.connected)
        try? await Task.sleep(nanoseconds: 100_000_000)

        sut.toggleConnection()

        // Then
        #expect(mockRepository.disconnectCalled)
        #expect(connectedReached)
    }

    @Test("Connection button title returns Start when disconnected")
    func connectionButtonTitleWhenDisconnectedReturnsStart() {
        // Given
        let (sut, _) = makeSUT()

        // Then
        #expect(sut.connectionButtonTitle == "Start")
    }

    @Test("Price update updates stock price")
    func priceUpdateUpdatesStockPrice() async {
        // Given
        let (sut, mockRepository) = makeSUT()
        let update = PriceUpdate(symbol: "AAPL", price: 200.00, timestamp: Date())
        var cancellables = Set<AnyCancellable>()

        // Start observing changes (helps ensure binding is active)
        sut.$stocks
            .dropFirst()
            .sink { _ in }
            .store(in: &cancellables)

        // When
        mockRepository.simulatePriceUpdate(update)
        try? await Task.sleep(nanoseconds: 100_000_000)

        // Then
        let updatedStock = sut.stocks.first { $0.symbol == "AAPL" }
        #expect(updatedStock?.currentPrice == 200.00)
    }
}
