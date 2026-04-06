// MARK: - PriceIndicatorView -

import SwiftUI

struct PriceIndicatorView: View {
    // MARK: - Size -

    enum Size {
        case small
        case large

        var iconSize: CGFloat {
            switch self {
            case .small:
                12
            case .large:
                20
            }
        }
    }

    // MARK: - Properties -

    let direction: PriceDirection
    let size: Size

    // MARK: - Body -

    var body: some View {
        Image(systemName: direction.icon)
            .font(.system(size: size.iconSize, weight: .bold))
            .foregroundColor(Color.forPriceDirection(direction))
            .animation(.easeInOut(duration: 0.2), value: direction)
    }
}

// MARK: - Preview -

#Preview {
    HStack(spacing: 20) {
        VStack(spacing: 8) {
            PriceIndicatorView(direction: .increase, size: .small)
            PriceIndicatorView(direction: .decrease, size: .small)
            PriceIndicatorView(direction: .unchanged, size: .small)
        }

        VStack(spacing: 8) {
            PriceIndicatorView(direction: .increase, size: .large)
            PriceIndicatorView(direction: .decrease, size: .large)
            PriceIndicatorView(direction: .unchanged, size: .large)
        }
    }
    .padding()
}
