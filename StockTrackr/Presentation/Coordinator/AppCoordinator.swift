// MARK: - AppCoordinator -

import SwiftUI

@MainActor
final class AppCoordinator: ObservableObject {
    // MARK: - Navigation -

    enum Route: Hashable {
        case symbolsList
        case symbolDetail(Stock)

        func hash(into hasher: inout Hasher) {
            switch self {
            case .symbolsList:
                hasher.combine("symbolsList")
            case let .symbolDetail(stock):
                hasher.combine("symbolDetail")
                hasher.combine(stock.id)
            }
        }

        static func == (lhs: Route, rhs: Route) -> Bool {
            switch (lhs, rhs) {
            case (.symbolsList, .symbolsList):
                true
            case let (.symbolDetail(lhsStock), .symbolDetail(rhsStock)):
                lhsStock.id == rhsStock.id
            default:
                false
            }
        }
    }

    // MARK: - Properties -

    @Published var navigationPath = NavigationPath()

    private let container = DependencyContainer.shared

    // MARK: - Navigation Methods -

    func navigateToSymbolDetail(_ stock: Stock) {
        navigationPath.append(Route.symbolDetail(stock))
    }

    func navigateBack() {
        guard !navigationPath.isEmpty else { return }
        navigationPath.removeLast()
    }

    func popToRoot() {
        navigationPath = NavigationPath()
    }

    // MARK: - View Factory Methods -

    @ViewBuilder
    func makeSymbolsListView() -> some View {
        SymbolsListView(
            viewModel: container.makeSymbolsListViewModel(),
            coordinator: self
        )
    }

    @ViewBuilder
    func makeSymbolDetailView(for stock: Stock) -> some View {
        SymbolDetailView(
            viewModel: container.makeSymbolDetailViewModel(stock: stock)
        )
    }
}

// MARK: - CoordinatorView -

struct CoordinatorView: View {
    // MARK: - Properties -

    @ObservedObject var coordinator: AppCoordinator

    // MARK: - Body -

    var body: some View {
        NavigationStack(path: $coordinator.navigationPath) {
            coordinator.makeSymbolsListView()
                .navigationDestination(for: AppCoordinator.Route.self) { route in
                    switch route {
                    case .symbolsList:
                        coordinator.makeSymbolsListView()
                    case let .symbolDetail(stock):
                        coordinator.makeSymbolDetailView(for: stock)
                    }
                }
        }
    }
}
