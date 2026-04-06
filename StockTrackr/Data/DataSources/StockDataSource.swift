import Foundation

// MARK: - StockDataSourceProtocol -

@MainActor
protocol StockDataSourceProtocol {
    func getStocks() -> [Stock]
}

// MARK: - StockDataSource -

@MainActor
final class StockDataSource: StockDataSourceProtocol {
    private let fileName = "stocksList.json"

    // MARK: - Methods -

    func getStocks() -> [Stock] {
        // 1. Locate the file in the app bundle
        guard let url = Bundle.main.url(forResource: fileName, withExtension: nil) else {
            print("Error: Could not find \(fileName) in bundle.")
            return []
        }

        do {
            // 2. Load the data from the file
            let data = try Data(contentsOf: url)

            // 3. Decode the JSON into an array of Stock objects
            let decoder = JSONDecoder()
            let stocks = try decoder.decode([Stock].self, from: data)

            return stocks
        } catch {
            print("Error: Failed to decode \(fileName) - \(error)")
            return []
        }
    }
}
