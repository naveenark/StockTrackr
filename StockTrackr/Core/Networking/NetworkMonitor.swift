import Combine
import Foundation
import Network

// MARK: - ConnectionType -

enum ConnectionType: Sendable {
    case wifi
    case cellular
    case wiredEthernet
    case unknown
    case none
}

// MARK: - NetworkMonitorProtocol -

@MainActor
protocol NetworkMonitorProtocol: Sendable {
    var isConnected: Bool { get }
    var connectionType: ConnectionType { get }
    var isConnectedPublisher: AnyPublisher<Bool, Never> { get }
}

// MARK: - NetworkMonitor -

@MainActor
final class NetworkMonitor: NetworkMonitorProtocol, ObservableObject {
    // MARK: - Shared Instance -

    static let shared = NetworkMonitor()

    // MARK: - Properties -

    private let monitor: NWPathMonitor
    private let queue = DispatchQueue(label: "com.stocktracker.networkmonitor")

    @Published private(set) var isConnected: Bool = true
    @Published private(set) var connectionType: ConnectionType = .unknown

    var isConnectedPublisher: AnyPublisher<Bool, Never> {
        $isConnected.eraseToAnyPublisher()
    }

    // MARK: - Initialization -

    private init() {
        monitor = NWPathMonitor()
        startMonitoring()
    }

    // MARK: - Methods -

    func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
                self?.connectionType = self?.getConnectionType(from: path) ?? .unknown
            }
        }
        monitor.start(queue: queue)
    }

    func stopMonitoring() {
        monitor.cancel()
    }

    // MARK: - Private Methods -

    private func getConnectionType(from path: NWPath) -> ConnectionType {
        if path.usesInterfaceType(.wifi) {
            .wifi
        } else if path.usesInterfaceType(.cellular) {
            .cellular
        } else if path.usesInterfaceType(.wiredEthernet) {
            .wiredEthernet
        } else if path.status == .satisfied {
            .unknown
        } else {
            .none
        }
    }
}
