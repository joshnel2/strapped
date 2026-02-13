import Foundation

struct VerificationSubmission: Codable {
    let userId: String
    let faceImageBase64: String
    let idType: String
    let idFrontBase64: String
    let idBackBase64: String?
}

struct VerificationResult: Codable {
    let status: User.VerificationStatus
    let message: String
    let confidence: Double?
}

class VerificationService {
    static let shared = VerificationService()
    private let network = NetworkManager.shared

    private init() {}

    func submitFaceVerification(imageData: Data) async throws -> VerificationResult {
        // In production, sends to Azure Cognitive Services for face analysis
        try await Task.sleep(nanoseconds: 2_000_000_000)

        return VerificationResult(
            status: .pendingID,
            message: "Face verification successful. Please upload your ID.",
            confidence: 0.95
        )
    }

    func submitIDVerification(idType: String, frontData: Data, backData: Data?) async throws -> VerificationResult {
        // In production, sends to Azure Form Recognizer for ID document analysis
        try await Task.sleep(nanoseconds: 2_500_000_000)

        return VerificationResult(
            status: .pendingReview,
            message: "ID submitted for review.",
            confidence: 0.92
        )
    }

    func submitFullVerification(
        faceData: Data,
        idType: String,
        idFrontData: Data,
        idBackData: Data?
    ) async throws -> VerificationResult {
        try await Task.sleep(nanoseconds: 3_000_000_000)

        return VerificationResult(
            status: .verified,
            message: "Verification complete! You're ready to start earning.",
            confidence: 0.94
        )
    }

    func checkVerificationStatus() async throws -> VerificationResult {
        try await Task.sleep(nanoseconds: 500_000_000)

        return VerificationResult(
            status: .verified,
            message: "Verified",
            confidence: nil
        )
    }
}
