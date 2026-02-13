import SwiftUI
import Combine

class AppState: ObservableObject {
    enum AppFlow {
        case splash
        case onboarding
        case auth
        case verification
        case main
    }

    @Published var currentFlow: AppFlow = .splash
    @Published var isLoading: Bool = false
    @Published var alertMessage: String?
    @Published var showAlert: Bool = false

    func showError(_ message: String) {
        alertMessage = message
        showAlert = true
    }

    func determineFlow(for user: User?) {
        guard let user = user else {
            currentFlow = .auth
            return
        }

        if !user.hasCompletedOnboarding {
            currentFlow = .onboarding
        } else if !user.isVerified {
            currentFlow = .verification
        } else {
            currentFlow = .main
        }
    }
}
