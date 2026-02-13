import Foundation

struct User: Codable, Identifiable {
    let id: String
    var email: String
    var fullName: String
    var phoneNumber: String
    var profileImageURL: String?
    var hasCompletedOnboarding: Bool
    var isVerified: Bool
    var verificationStatus: VerificationStatus
    var totalEarnings: Double
    var availableBalance: Double
    var rating: Double
    var totalRecordings: Int
    var createdAt: Date
    var updatedAt: Date

    enum VerificationStatus: String, Codable {
        case none = "none"
        case pendingFace = "pending_face"
        case pendingID = "pending_id"
        case pendingReview = "pending_review"
        case verified = "verified"
        case rejected = "rejected"
    }

    static var placeholder: User {
        User(
            id: "usr_placeholder",
            email: "user@strapped.app",
            fullName: "John Doe",
            phoneNumber: "+1234567890",
            profileImageURL: nil,
            hasCompletedOnboarding: true,
            isVerified: true,
            verificationStatus: .verified,
            totalEarnings: 1250.00,
            availableBalance: 340.50,
            rating: 4.8,
            totalRecordings: 42,
            createdAt: Date(),
            updatedAt: Date()
        )
    }
}
