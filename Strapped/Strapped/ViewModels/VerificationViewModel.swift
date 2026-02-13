import SwiftUI
import Combine

@MainActor
class VerificationViewModel: ObservableObject {
    @Published var faceCaptured = false
    @Published var faceImageData: Data?
    @Published var idCaptured = false
    @Published var idType: String?
    @Published var idFrontData: Data?
    @Published var idBackData: Data?
    @Published var isSubmitting = false
    @Published var verificationResult: VerificationResult?
    @Published var errorMessage: String?

    private let verificationService = VerificationService.shared

    func submitFaceVerification() async {
        guard let faceData = faceImageData else {
            errorMessage = "No face image captured"
            return
        }

        isSubmitting = true
        do {
            verificationResult = try await verificationService.submitFaceVerification(imageData: faceData)
        } catch {
            errorMessage = error.localizedDescription
        }
        isSubmitting = false
    }

    func submitIDVerification() async {
        guard let frontData = idFrontData else {
            errorMessage = "No ID front image captured"
            return
        }

        isSubmitting = true
        do {
            verificationResult = try await verificationService.submitIDVerification(
                idType: idType ?? "Unknown",
                frontData: frontData,
                backData: idBackData
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        isSubmitting = false
    }

    func submitFullVerification() async {
        guard let faceData = faceImageData,
              let frontData = idFrontData else {
            errorMessage = "Missing verification data"
            return
        }

        isSubmitting = true
        do {
            verificationResult = try await verificationService.submitFullVerification(
                faceData: faceData,
                idType: idType ?? "Unknown",
                idFrontData: frontData,
                idBackData: idBackData
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        isSubmitting = false
    }
}
