import Foundation

struct Transaction: Codable, Identifiable {
    let id: String
    var userId: String
    var amount: Double
    var type: TransactionType
    var status: TransactionStatus
    var description: String
    var recordingId: String?
    var jobId: String?
    var createdAt: Date

    enum TransactionType: String, Codable {
        case earning = "earning"
        case withdrawal = "withdrawal"
        case bonus = "bonus"
        case refund = "refund"
    }

    enum TransactionStatus: String, Codable {
        case pending = "pending"
        case completed = "completed"
        case failed = "failed"
    }

    var formattedAmount: String {
        let sign = type == .withdrawal ? "-" : "+"
        return "\(sign)$\(String(format: "%.2f", abs(amount)))"
    }

    var iconName: String {
        switch type {
        case .earning: return "arrow.down.circle.fill"
        case .withdrawal: return "arrow.up.circle.fill"
        case .bonus: return "star.circle.fill"
        case .refund: return "arrow.uturn.left.circle.fill"
        }
    }

    static var placeholder: Transaction {
        Transaction(
            id: "txn_placeholder",
            userId: "usr_placeholder",
            amount: 25.00,
            type: .earning,
            status: .completed,
            description: "Recording: Downtown Festival",
            recordingId: "rec_placeholder",
            jobId: "job_placeholder",
            createdAt: Date()
        )
    }
}
