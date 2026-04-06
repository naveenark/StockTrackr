// MARK: - SymbolDetailView -

import SwiftUI

struct SymbolDetailView: View {
    // MARK: - Properties -

    @ObservedObject var viewModel: SymbolDetailViewModel

    // MARK: - Body -

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                priceCard
                descriptionCard
            }
            .padding()
        }
        .navigationTitle(viewModel.stock.symbol)
        .navigationBarTitleDisplayMode(.large)
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Price Card -

    private var priceCard: some View {
        VStack(spacing: 16) {
            Text(viewModel.stock.name)
                .font(.headline)
                .foregroundColor(.secondary)

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(viewModel.stock.currentPrice.formattedPrice)
                    .font(.system(size: 48, weight: .bold, design: .rounded))

                PriceIndicatorView(
                    direction: viewModel.stock.priceDirection,
                    size: .large
                )
            }

            HStack(spacing: 16) {
                priceChangeView
                percentageChangeView
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
    }

    // MARK: - Price Change View -

    private var priceChangeView: some View {
        VStack(spacing: 4) {
            Text(.localizable(.detailChange))
                .font(.caption)
                .foregroundColor(.secondary)

            Text(viewModel.stock.priceChange.formattedChange)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.forPriceDirection(viewModel.stock.priceDirection))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(8)
    }

    // MARK: - Percentage Change View -

    private var percentageChangeView: some View {
        VStack(spacing: 4) {
            Text(.localizable(.detailPercentage))
                .font(.caption)
                .foregroundColor(.secondary)

            Text(viewModel.stock.priceChangePercentage.formattedPercentage)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.forPriceDirection(viewModel.stock.priceDirection))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(8)
    }

    // MARK: - Description Card -

    private var descriptionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(.localizable(.detailAbout))
                .font(.headline)

            Text(viewModel.stock.description)
                .font(.body)
                .foregroundColor(.secondary)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
}

// MARK: - Preview -

#Preview {
    NavigationStack {
        SymbolDetailView(
            viewModel: SymbolDetailViewModel(
                stock: Stock(
                    symbol: "AAPL",
                    name: "Apple Inc.",
                    currentPrice: 178.50,
                    previousPrice: 175.25,
                    description: "Apple Inc. markets smartphones"
                ),
                observePriceUpdatesUseCase: ObservePriceUpdatesUseCase(
                    repository: StockRepository(
                        webSocketService: WebSocketService(
                            networkMonitor: NetworkMonitor.shared
                        ),
                        dataSource: StockDataSource()
                    )
                )
            )
        )
    }
}
