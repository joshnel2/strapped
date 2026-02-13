import Foundation

struct EarningsData: Codable {
    let totalEarnings: Double
    let availableBalance: Double
    let pendingBalance: Double
    let totalRecordings: Int
    let avgPerJob: Double
    let rating: Double
}

struct DailyEarnings: Identifiable {
    let id = UUID()
    let day: String
    let amount: Double
}

class EarningsService {
    static let shared = EarningsService()
    private let network = NetworkManager.shared

    private init() {}

    func fetchEarnings() async throws -> EarningsData {
        try await Task.sleep(nanoseconds: 800_000_000)

        return EarningsData(
            totalEarnings: 1250.00,
            availableBalance: 340.50,
            pendingBalance: 53.00,
            totalRecordings: 42,
            avgPerJob: 29.76,
            rating: 4.8
        )
    }

    func fetchTransactions(page: Int = 1) async throws -> [Transaction] {
        try await Task.sleep(nanoseconds: 600_000_000)
        return Self.mockTransactions
    }

    func fetchWeeklyEarnings() async throws -> [DailyEarnings] {
        try await Task.sleep(nanoseconds: 400_000_000)
        return Self.mockWeeklyData
    }

    func requestCashOut(amount: Double, method: String) async throws {
        try await Task.sleep(nanoseconds: 1_500_000_000)
        // In production, triggers a payout via Azure backend
    }

    // MARK: - Mock Data

    static let mockTransactions: [Transaction] = [
        Transaction(id: "txn_001", userId: "usr_current", amount: 25.00, type: .earning, status: .completed, description: "Downtown Festival Walk", recordingId: "rec_001", jobId: "job_001", createdAt: Calendar.current.date(byAdding: .hour, value: -3, to: Date())!),
        Transaction(id: "txn_002", userId: "usr_current", amount: 35.00, type: .earning, status: .completed, description: "Park Nature Walk", recordingId: "rec_002", jobId: "job_003", createdAt: Calendar.current.date(byAdding: .day, value: -1, to: Date())!),
        Transaction(id: "txn_003", userId: "usr_current", amount: 50.00, type: .withdrawal, status: .completed, description: "Cash out to Bank", recordingId: nil, jobId: nil, createdAt: Calendar.current.date(byAdding: .day, value: -2, to: Date())!),
        Transaction(id: "txn_004", userId: "usr_current", amount: 5.00, type: .bonus, status: .completed, description: "Festival bonus reward", recordingId: "rec_001", jobId: "job_001", createdAt: Calendar.current.date(byAdding: .day, value: -2, to: Date())!),
        Transaction(id: "txn_005", userId: "usr_current", amount: 18.00, type: .earning, status: .pending, description: "Market Street Survey", recordingId: "rec_003", jobId: "job_005", createdAt: Date())
    ]

    static let mockWeeklyData: [DailyEarnings] = [
        DailyEarnings(day: "Mon", amount: 25),
        DailyEarnings(day: "Tue", amount: 45),
        DailyEarnings(day: "Wed", amount: 15),
        DailyEarnings(day: "Thu", amount: 60),
        DailyEarnings(day: "Fri", amount: 35),
        DailyEarnings(day: "Sat", amount: 80),
        DailyEarnings(day: "Sun", amount: 40)
    ]
}
