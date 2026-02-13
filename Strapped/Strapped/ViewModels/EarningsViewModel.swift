import SwiftUI
import Combine

@MainActor
class EarningsViewModel: ObservableObject {
    @Published var totalEarnings: Double = 0
    @Published var availableBalance: Double = 0
    @Published var pendingBalance: Double = 0
    @Published var totalRecordings: Int = 0
    @Published var avgPerJob: Double = 0
    @Published var rating: Double = 0
    @Published var recentTransactions: [Transaction] = []
    @Published var weeklyEarnings: [DailyEarnings] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let earningsService = EarningsService.shared

    init() {
        Task {
            await fetchAll()
        }
    }

    func fetchAll() async {
        isLoading = true

        async let earningsTask = earningsService.fetchEarnings()
        async let transactionsTask = earningsService.fetchTransactions()
        async let weeklyTask = earningsService.fetchWeeklyEarnings()

        do {
            let earnings = try await earningsTask
            totalEarnings = earnings.totalEarnings
            availableBalance = earnings.availableBalance
            pendingBalance = earnings.pendingBalance
            totalRecordings = earnings.totalRecordings
            avgPerJob = earnings.avgPerJob
            rating = earnings.rating

            recentTransactions = try await transactionsTask
            weeklyEarnings = try await weeklyTask
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func cashOut(amount: Double, method: String) async {
        isLoading = true

        do {
            try await earningsService.requestCashOut(amount: amount, method: method)
            availableBalance -= amount
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
