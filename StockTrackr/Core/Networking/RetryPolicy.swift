// MARK: - RetryPolicy -

import Foundation

struct RetryPolicy: Sendable {
    // MARK: - Properties -

    let maxRetries: Int
    let initialDelay: TimeInterval
    let maxDelay: TimeInterval
    let multiplier: Double
    let jitterFactor: Double

    // MARK: - Default Policies -

    static let `default` = RetryPolicy(
        maxRetries: 3,
        initialDelay: 1.0,
        maxDelay: 30.0,
        multiplier: 2.0,
        jitterFactor: 0.1
    )

    static let aggressive = RetryPolicy(
        maxRetries: 5,
        initialDelay: 0.5,
        maxDelay: 60.0,
        multiplier: 2.0,
        jitterFactor: 0.2
    )

    static let conservative = RetryPolicy(
        maxRetries: 2,
        initialDelay: 2.0,
        maxDelay: 10.0,
        multiplier: 1.5,
        jitterFactor: 0.1
    )

    // MARK: - Methods -

    func delay(for attempt: Int) -> TimeInterval {
        let exponentialDelay = initialDelay * pow(multiplier, Double(attempt))
        let cappedDelay = min(exponentialDelay, maxDelay)
        let jitter = cappedDelay * jitterFactor * Double.random(in: -1 ... 1)
        return max(0, cappedDelay + jitter)
    }

    func shouldRetry(attempt: Int) -> Bool {
        attempt < maxRetries
    }
}

// MARK: - RetryExecutor -

actor RetryExecutor {
    // MARK: - Methods -

    func execute<T>(
        policy: RetryPolicy = .default,
        operation: @escaping () async throws -> T
    ) async throws -> T {
        var lastError: Error?

        for attempt in 0 ..< policy.maxRetries {
            do {
                return try await operation()
            } catch {
                lastError = error

                if policy.shouldRetry(attempt: attempt) {
                    let delay = policy.delay(for: attempt)
                    try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                }
            }
        }

        throw lastError ?? RetryError.maxRetriesExceeded
    }
}

// MARK: - RetryError -

enum RetryError: Error, Sendable {
    case maxRetriesExceeded
}
