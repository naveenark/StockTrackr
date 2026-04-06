// MARK: - ManageConnectionUseCase -

import Combine
import Foundation

@MainActor
protocol ManageConnectionUseCaseProtocol {
    var connectionStatus: AnyPublisher<ConnectionStatus, Never> { get }
    func connect()
    func disconnect()
}

// MARK: - ManageConnectionUseCase -

@MainActor
final class ManageConnectionUseCase: ManageConnectionUseCaseProtocol {
    // MARK: - Properties -

    private let repository: StockRepositoryProtocol

    var connectionStatus: AnyPublisher<ConnectionStatus, Never> {
        repository.connectionStatus
    }

    // MARK: - Initialization -

    init(repository: StockRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - Methods -

    func connect() {
        repository.connect()
    }

    func disconnect() {
        repository.disconnect()
    }
}
