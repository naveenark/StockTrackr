// MARK: - ConnectionStatusView -

import SwiftUI

struct ConnectionStatusView: View {
    // MARK: - Properties -

    let status: ConnectionStatus

    // MARK: - Body -

    var body: some View {
        HStack(spacing: 8) {
            statusIcon
            statusText
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(backgroundColor)
        .cornerRadius(8)
        .animation(.easeInOut(duration: 0.3), value: status)
    }

    // MARK: - Status Icon -

    private var statusIcon: some View {
        Image(systemName: status.icon)
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(Color.forConnectionStatus(status))
    }

    // MARK: - Status Text -

    private var statusText: some View {
        Text(status.displayText)
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(Color.forConnectionStatus(status))
    }

    // MARK: - Background Color -

    private var backgroundColor: Color {
        Color.forConnectionStatus(status).opacity(0.15)
    }
}

// MARK: - Preview -

#Preview {
    VStack(spacing: 16) {
        ConnectionStatusView(status: .connected)
        ConnectionStatusView(status: .disconnected)
        ConnectionStatusView(status: .connecting)
    }
    .padding()
}
