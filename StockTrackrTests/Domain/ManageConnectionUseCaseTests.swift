// MARK: - ManageConnectionUseCaseTests -

import Combine
@testable import StockTrackr
import Testing

@Suite("ManageConnectionUseCase Tests")
@MainActor
struct ManageConnectionUseCaseTests {
    // MARK: - Tests -

    @Test("Connect calls repository connect")
    func connectCallsRepositoryConnect() {
        // Given
        let mockRepository = MockStockRepository()
        let sut = ManageConnectionUseCase(repository: mockRepository)

        // When
        sut.connect()

        // Then
        #expect(mockRepository.connectCalled)
    }

    @Test("Disconnect calls repository disconnect")
    func disconnectCallsRepositoryDisconnect() {
        // Given
        let mockRepository = MockStockRepository()
        let sut = ManageConnectionUseCase(repository: mockRepository)

        // When
        sut.disconnect()

        // Then
        #expect(mockRepository.disconnectCalled)
    }

    @Test("Connection status publishes status changes")
    func connectionStatusPublishesStatusChanges() async {
        // Given
        let mockRepository = MockStockRepository()
        let sut = ManageConnectionUseCase(repository: mockRepository)
        var cancellables = Set<AnyCancellable>()
        var receivedStatus: ConnectionStatus?

        sut.connectionStatus
            .dropFirst()
            .sink { status in
                receivedStatus = status
            }
            .store(in: &cancellables)

        // When
        mockRepository.simulateConnectionStatus(.connected)
        try? await Task.sleep(nanoseconds: 100_000_000)

        // Then
        #expect(receivedStatus == .connected)
    }
}
