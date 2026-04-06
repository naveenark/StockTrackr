import Combine
import Foundation

private final class WebSocketDelegateProxy: NSObject, URLSessionWebSocketDelegate, Sendable {
    private let onOpen: @Sendable () -> Void
    private let onClose: @Sendable () -> Void
    private let onError: @Sendable (Error?) -> Void

    init(
        onOpen: @escaping @Sendable () -> Void,
        onClose: @escaping @Sendable () -> Void,
        onError: @escaping @Sendable (Error?) -> Void
    ) {
        self.onOpen = onOpen
        self.onClose = onClose
        self.onError = onError
    }

    func urlSession(
        _: URLSession,
        webSocketTask _: URLSessionWebSocketTask,
        didOpenWithProtocol _: String?
    ) {
        onOpen()
    }

    func urlSession(
        _: URLSession,
        webSocketTask _: URLSessionWebSocketTask,
        didCloseWith _: URLSessionWebSocketTask.CloseCode,
        reason _: Data?
    ) {
        onClose()
    }

    func urlSession(
        _: URLSession,
        task _: URLSessionTask,
        didCompleteWithError error: Error?
    ) {
        onError(error)
    }
}

@MainActor
final class WebSocketService: NSObject, WebSocketServiceProtocol {
    private let networkMonitor: any NetworkMonitorProtocol

    private var webSocketTask: URLSessionWebSocketTask?
    private var urlSession: URLSession?
    private var pingTimer: Timer?
    private var reconnectAttempts = 0
    private var isManuallyDisconnected = false

    private let messageSubject = PassthroughSubject<String, Never>()
    private let connectionStatusSubject = CurrentValueSubject<ConnectionStatus, Never>(.disconnected)
    private var cancellables = Set<AnyCancellable>()

    var messagePublisher: AnyPublisher<String, Never> {
        messageSubject.eraseToAnyPublisher()
    }

    var connectionStatusPublisher: AnyPublisher<ConnectionStatus, Never> {
        connectionStatusSubject.eraseToAnyPublisher()
    }

    init(networkMonitor: any NetworkMonitorProtocol) {
        self.networkMonitor = networkMonitor
        super.init()
        setupNetworkMonitoring()
    }

    func connect() {
        guard connectionStatusSubject.value != .connected else { return }
        isManuallyDisconnected = false

        guard networkMonitor.isConnected else {
            connectionStatusSubject.send(.disconnected)
            return
        }

        connectionStatusSubject.send(.connecting)

        guard let webSocketURL = URL(string: AppConfig.shared.appConfig.webSocketURL) else { return }
        let proxy = WebSocketDelegateProxy(
            onOpen: { [weak self] in Task { @MainActor in self?.handleOpen() } },
            onClose: { [weak self] in Task { @MainActor in self?.handleDisconnection() } },
            onError: { [weak self] error in
                if error != nil { Task { @MainActor in self?.handleDisconnection() } }
            }
        )

        urlSession = URLSession(
            configuration: .default,
            delegate: proxy,
            delegateQueue: nil
        )

        webSocketTask = urlSession?.webSocketTask(with: webSocketURL)
        webSocketTask?.resume()

        receiveMessage()
        startPingTimer()
    }

    func disconnect() {
        isManuallyDisconnected = true
        reconnectAttempts = 0
        performDisconnect()
    }

    func send(message: String) {
        guard connectionStatusSubject.value == .connected else { return }
        let wsMessage = URLSessionWebSocketTask.Message.string(message)

        webSocketTask?.send(wsMessage) { [weak self] error in
            if error != nil {
                Task { @MainActor in self?.handleDisconnection() }
            }
        }
    }

    // MARK: - Private Logic -

    private func handleOpen() {
        reconnectAttempts = 0
        connectionStatusSubject.send(.connected)
    }

    private func handleDisconnection() {
        performDisconnect()
        if !isManuallyDisconnected {
            attemptReconnect()
        }
    }

    private func setupNetworkMonitoring() {
        networkMonitor.isConnectedPublisher
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isConnected in
                guard let self else { return }

                if isConnected, !isManuallyDisconnected, connectionStatusSubject.value == .disconnected {
                    attemptReconnect()
                } else if !isConnected {
                    handleDisconnection()
                }
            }
            .store(in: &cancellables)
    }

    private func receiveMessage() {
        webSocketTask?.receive { [weak self] result in
            Task { @MainActor in
                guard let self else { return }
                switch result {
                case let .success(message):
                    if case let .string(text) = message {
                        self.messageSubject.send(text)
                    }
                    self.receiveMessage()
                case .failure:
                    self.handleDisconnection()
                }
            }
        }
    }

    private func startPingTimer() {
        pingTimer = Timer.scheduledTimer(
            withTimeInterval: AppConfig.shared.appConfig.webSocketPingIntervalValue,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor in self?.sendPing() }
        }
    }

    private func sendPing() {
        webSocketTask?.sendPing { [weak self] error in
            if error != nil {
                Task { @MainActor in self?.handleDisconnection() }
            }
        }
    }

    private func performDisconnect() {
        pingTimer?.invalidate()
        pingTimer = nil
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        urlSession?.invalidateAndCancel()
        urlSession = nil
        connectionStatusSubject.send(.disconnected)
    }

    private func attemptReconnect() {
        guard reconnectAttempts < AppConfig.shared.appConfig.maxReconnectAttemptsValue else { return }
        reconnectAttempts += 1
        Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            self.connect()
        }
    }
}
