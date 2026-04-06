// MARK: - GetStocksUseCaseTests -

@testable import StockTrackr
import Testing

@Suite("GetStocksUseCase Tests")
@MainActor
struct GetStocksUseCaseTests {
    // MARK: - Tests -

    @Test("Execute returns stocks from repository")
    func executeReturnsStocksFromRepository() async {
        // Given
        let mockRepository = MockStockRepository()
        let sut = GetStocksUseCase(repository: mockRepository)
        let expectedStocks = mockRepository.getStocks()

        // When
        let result = sut.execute()

        // Then
        #expect(result.count == expectedStocks.count)
        #expect(result.first?.symbol == expectedStocks.first?.symbol)
    }
}
