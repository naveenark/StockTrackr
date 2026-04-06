// MARK: - StockTests -

@testable import StockTrackr
import Testing

@Suite("Stock Entity Tests")
struct StockTests {
    // MARK: - Price Change Tests -

    @Test("Price change returns positive value when price increases")
    func priceChangeWhenPriceIncreasesReturnsPositiveChange() {
        // Given
        let stock = Stock(
            symbol: "AAPL",
            name: "Apple Inc.",
            currentPrice: 180.00,
            previousPrice: 175.00,
            description: "Test"
        )

        // When
        let priceChange = stock.priceChange

        // Then
        #expect(abs(priceChange - 5.00) < 0.01)
    }

    @Test("Price change returns negative value when price decreases")
    func priceChangeWhenPriceDecreasesReturnsNegativeChange() {
        // Given
        let stock = Stock(
            symbol: "AAPL",
            name: "Apple Inc.",
            currentPrice: 170.00,
            previousPrice: 175.00,
            description: "Test"
        )

        // When
        let priceChange = stock.priceChange

        // Then
        #expect(abs(priceChange - -5.00) < 0.01)
    }

    // MARK: - Price Change Percentage Tests -

    @Test("Price change percentage calculates correctly")
    func priceChangePercentageCalculatesCorrectly() {
        // Given
        let stock = Stock(
            symbol: "AAPL",
            name: "Apple Inc.",
            currentPrice: 110.00,
            previousPrice: 100.00,
            description: "Test"
        )

        // When
        let percentage = stock.priceChangePercentage

        // Then
        #expect(abs(percentage - 10.0) < 0.01)
    }

    @Test("Price change percentage returns zero when previous price is zero")
    func priceChangePercentageWhenPreviousPriceIsZeroReturnsZero() {
        // Given
        let stock = Stock(
            symbol: "AAPL",
            name: "Apple Inc.",
            currentPrice: 100.00,
            previousPrice: 0.00,
            description: "Test"
        )

        // When
        let percentage = stock.priceChangePercentage

        // Then
        #expect(percentage == 0.0)
    }

    // MARK: - Price Direction Tests -

    @Test("Price direction returns up when price increases")
    func priceDirectionWhenPriceIncreasesReturnsUp() {
        // Given
        let stock = Stock(
            symbol: "AAPL",
            name: "Apple Inc.",
            currentPrice: 180.00,
            previousPrice: 175.00,
            description: "Test"
        )

        // When
        let direction = stock.priceDirection

        // Then
        #expect(direction == .increase)
    }

    @Test("Price direction returns down when price decreases")
    func priceDirectionWhenPriceDecreasesReturnsDown() {
        // Given
        let stock = Stock(
            symbol: "AAPL",
            name: "Apple Inc.",
            currentPrice: 170.00,
            previousPrice: 175.00,
            description: "Test"
        )

        // When
        let direction = stock.priceDirection

        // Then
        #expect(direction == .decrease)
    }

    @Test("Price direction returns unchanged when price stays the same")
    func priceDirectionWhenPriceUnchangedReturnsUnchanged() {
        // Given
        let stock = Stock(
            symbol: "AAPL",
            name: "Apple Inc.",
            currentPrice: 175.00,
            previousPrice: 175.00,
            description: "Test"
        )

        // When
        let direction = stock.priceDirection

        // Then
        #expect(direction == .unchanged)
    }
}
