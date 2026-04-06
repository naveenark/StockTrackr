// MARK: - StockRowView -

import SwiftUI

struct StockRowView: View {
    // MARK: - Properties -

    let stock: Stock

    // MARK: - Body -

    var body: some View {
        HStack(spacing: 12) {
            symbolInfo
            Spacer()
            priceInfo
        }
        .padding(.vertical, 8)
    }

    // MARK: - Symbol Info -

    private var symbolInfo: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(stock.symbol)
                .font(.headline)
                .fontWeight(.semibold)

            Text(stock.name)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
    }

    // MARK: - Price Info -

    private var priceInfo: some View {
        VStack(alignment: .trailing, spacing: 4) {
            HStack(spacing: 4) {
                Text(stock.currentPrice.formattedPrice)
                    .font(.headline)
                    .fontWeight(.semibold)

                PriceIndicatorView(
                    direction: stock.priceDirection,
                    size: .small
                )
            }

            Text(stock.priceChange.formattedChange)
                .font(.subheadline)
                .foregroundColor(Color.forPriceDirection(stock.priceDirection))
        }
    }
}

// MARK: - Preview -

#Preview {
    List {
        StockRowView(
            stock: Stock(
                symbol: "AAPL",
                name: "Apple Inc.",
                currentPrice: 178.50,
                previousPrice: 175.25,
                description: "Apple Inc."
            )
        )

        StockRowView(
            stock: Stock(
                symbol: "TSLA",
                name: "Tesla Inc.",
                currentPrice: 240.30,
                previousPrice: 245.60,
                description: "Tesla Inc."
            )
        )

        StockRowView(
            stock: Stock(
                symbol: "MSFT",
                name: "Microsoft Corp.",
                currentPrice: 378.90,
                previousPrice: 378.90,
                description: "Microsoft Corp."
            )
        )
    }
}
