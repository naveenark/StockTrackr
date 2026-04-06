// MARK: - WebSocketServiceTests -

import Combine
@testable import StockTrackr
import Testing

@Suite("WebSocketService Tests")
@MainActor
struct WebSocketServiceTests {
    // MARK: - Helper Methods -

    private func makeSUT() -> MockWebSocketService {
        MockWebSocketService()
    }

    // MARK: - Tests -

    @Test("Initial connection status is disconnected")
    func initialConnectionStatusIsDisconnected() async {
        // Given
        let sut = makeSUT()
        var cancellables = Set<AnyCancellable>()
        var receivedStatus: ConnectionStatus?

        // When
        sut.connectionStatusPublisher
            .first()
            .sink { status in
                receivedStatus = status
            }
            .store(in: &cancellables)

        // Then
        #expect(receivedStatus == .disconnected)
    }

    @Test("Connect changes status to connecting")
    func connectChangesStatusToConnecting() async {
        // Given
        let sut = makeSUT()
        var cancellables = Set<AnyCancellable>()
        var statusHistory: [ConnectionStatus] = []

        sut.connectionStatusPublisher
            .sink { status in
                statusHistory.append(status)
            }
            .store(in: &cancellables)

        // When
        sut.connect()
        // Yield so the dispatch asyncAfter in the mock can fire.
        try? await Task.sleep(nanoseconds: 250_000_000)

        // Then
        #expect(statusHistory.contains(.connecting))

        // Cleanup
        sut.disconnect()
    }

    @Test("Disconnect changes status to disconnected")
    func disconnectChangesStatusToDisconnected() async {
        // Given
        let sut = makeSUT()
        var cancellables = Set<AnyCancellable>()
        var receivedStatuses: [ConnectionStatus] = []

        sut.connectionStatusPublisher
            .sink { status in
                receivedStatuses.append(status)
            }
            .store(in: &cancellables)

        // When
        sut.disconnect()
        try? await Task.sleep(nanoseconds: 150_000_000)

        // Then
        #expect(receivedStatuses.last == .disconnected)
    }
}
