// MARK: - SymbolsListView -

import SwiftUI

struct SymbolsListView: View {
    // MARK: - Properties -

    @ObservedObject var viewModel: SymbolsListViewModel
    let coordinator: AppCoordinator

    // MARK: - Body -

    var body: some View {
        VStack(spacing: 0) {
            headerView
            sortingView
            stockListView
        }
        .navigationTitle(.localizable(.appTitle))
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                connectionButton
            }
        }
    }

    // MARK: - Header View -

    private var headerView: some View {
        ConnectionStatusView(status: viewModel.connectionStatus)
            .padding(.horizontal)
            .padding(.vertical, 8)
    }

    // MARK: - Sorting View -

    private var sortingView: some View {
        HStack {
            Text(.localizable(.sortLabel))
                .font(.subheadline)
                .foregroundColor(.secondary)

            Picker(.localizable(.sortLabel), selection: $viewModel.sortOption) {
                ForEach(SortOption.allCases, id: \.self) { option in
                    Text(option.localizedName).tag(option)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    // MARK: - Stock List View -

    private var stockListView: some View {
        List {
            ForEach(viewModel.sortedStocks) { stock in
                StockRowView(stock: stock)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        coordinator.navigateToSymbolDetail(stock)
                    }
            }
        }
        .listStyle(.plain)
    }

    // MARK: - Connection Button -

    private var connectionButton: some View {
        Button {
            viewModel.toggleConnection()
        } label: {
            Text(viewModel.connectionButtonTitle)
                .fontWeight(.semibold)
                .foregroundColor(viewModel.isConnected ? .red : .green)
        }
    }
}

// MARK: - Preview -

#Preview {
    NavigationStack {
        SymbolsListView(
            viewModel: DependencyContainer.shared.makeSymbolsListViewModel(),
            coordinator: AppCoordinator()
        )
    }
}
