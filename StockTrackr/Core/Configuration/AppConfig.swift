import Foundation

public struct InfoPropertyList: Codable, Sendable {
    enum CodingKeys: String, CodingKey {
        case appConfig = "AppConfiguration"
        case version = "CFBundleShortVersionString"
        case build = "CFBundleVersion"
        case bundleId = "CFBundleIdentifier"
    }

    let appConfig: AppConfiguration
    let version: String
    let build: String
    let bundleId: String
}

struct AppConfiguration: Codable, Sendable {
    enum CodingKeys: String, CodingKey {
        case webSocketURL = "WEBSOCKET_URL"
        case priceUpdateInterval = "PRICE_UPDATE_INTERVAL"
        case webSocketPingInterval = "WEBSOCKET_PING_INTERVAL"
        case maxReconnectAttempts = "MAX_RECONNECT_ATTEMPTS"
    }

    let webSocketURL: String
    let priceUpdateInterval: String
    let webSocketPingInterval: String
    let maxReconnectAttempts: String

    var priceUpdateIntervalValue: Double { Double(priceUpdateInterval) ?? 1.0 }
    var webSocketPingIntervalValue: Double { Double(webSocketPingInterval) ?? 1.0 }
    var maxReconnectAttemptsValue: Int { Int(maxReconnectAttempts) ?? 3 }
}

public enum AppConfig {
    public static let shared: InfoPropertyList = {
        guard let dict = Bundle.main.infoDictionary else {
            fatalError("InfoDictionary not found")
        }
        do {
            let data = try PropertyListSerialization.data(fromPropertyList: dict, format: .xml, options: 0)
            let decoder = PropertyListDecoder()
            return try decoder.decode(InfoPropertyList.self, from: data)
        } catch {
            fatalError("Failed to decode configuration: \(error)")
        }
    }()
}
