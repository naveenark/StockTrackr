import Foundation
import SwiftUI

@main
struct StockTrackrApp: App {
    @StateObject private var coordinator = AppCoordinator()

    var body: some Scene {
        WindowGroup {
            let isRTL = Locale.current.language.characterDirection == .rightToLeft
            CoordinatorView(coordinator: coordinator)
                .environment(\.layoutDirection, isRTL ? .rightToLeft : .leftToRight)
        }
    }
}
