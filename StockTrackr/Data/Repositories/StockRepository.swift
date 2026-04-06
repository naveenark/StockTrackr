// MARK: - StockRepository -

import Combine
import Foundation

@MainActor
final class StockRepository: StockRepositoryProtocol {
    // MARK: - Properties -

    private let webSocketService: WebSocketServiceProtocol
    private let dataSource: StockDataSourceProtocol
    private var cancellables = Set<AnyCancellable>()
    private var priceUpdateTimer: Timer?

    private let priceUpdateSubject = PassthroughSubject<PriceUpdate, Never>()

    var priceUpdates: AnyPublisher<PriceUpdate, Never> {
        priceUpdateSubject.eraseToAnyPublisher()
    }

    var connectionStatus: AnyPublisher<ConnectionStatus, Never> {
        webSocketService.connectionStatusPublisher
    }

    private var stocks: [Stock]

    // MARK: - Initialization -

    init(
        webSocketService: WebSocketServiceProtocol,
        dataSource: StockDataSourceProtocol
    ) {
        self.webSocketService = webSocketService
        self.dataSource = dataSource
        stocks = dataSource.getStocks()
        setupWebSocketListener()
        observeConnectionForSimulation()
    }

    // MARK: - StockRepositoryProtocol -

    func getStocks() -> [Stock] {
        stocks
    }

    func connect() {
        webSocketService.connect()
    }

    func disconnect() {
        stopPriceSimulation()
        webSocketService.disconnect()
    }

    // MARK: - Private Methods -

    private func setupWebSocketListener() {
        webSocketService.messagePublisher
            .compactMap { [weak self] message -> PriceUpdate? in
                self?.parsePriceUpdate(from: message)
            }
            .sink { [weak self] update in
                self?.priceUpdateSubject.send(update)
            }
            .store(in: &cancellables)
    }

    private func observeConnectionForSimulation() {
        webSocketService.connectionStatusPublisher
            .sink { [weak self] status in
                if status == .connected {
                    self?.startPriceSimulation()
                } else {
                    self?.stopPriceSimulation()
                }
            }
            .store(in: &cancellables)
    }

    private func parsePriceUpdate(from message: String) -> PriceUpdate? {
        guard let data = message.data(using: .utf8) else { return nil }

        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(PriceUpdate.self, from: data)
        } catch {
            return nil
        }
    }

    private func startPriceSimulation() {
        priceUpdateTimer = Timer.scheduledTimer(
            withTimeInterval: AppConfig.shared.appConfig.priceUpdateIntervalValue,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor in
                self?.generateAndSendPriceUpdate()
            }
        }
    }

    private func stopPriceSimulation() {
        priceUpdateTimer?.invalidate()
        priceUpdateTimer = nil
    }

    private func generateAndSendPriceUpdate() {
        guard let randomStock = stocks.randomElement() else { return }

        let changePercent = Double.random(in: -0.02 ... 0.02)
        let newPrice = randomStock.currentPrice * (1 + changePercent)
        let roundedPrice = (newPrice * 100).rounded() / 100

        let update = PriceUpdate(
            symbol: randomStock.symbol,
            price: roundedPrice,
            timestamp: Date()
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        guard let jsonData = try? encoder.encode(update) else { return }
        if let jsonString = String(data: jsonData, encoding: .utf8) {
            webSocketService.send(message: jsonString)
        }
    }
}
