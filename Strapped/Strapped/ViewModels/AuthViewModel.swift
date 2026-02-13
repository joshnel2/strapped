import SwiftUI
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let authService = AuthService.shared

    init() {
        // Check if user is already logged in
        if authService.isLoggedIn() {
            currentUser = authService.getCurrentUser()
            isAuthenticated = currentUser != nil
        }
    }

    func login(email: String, password: String) async {
        isLoading = true
        errorMessage = nil

        do {
            let user = try await authService.login(email: email, password: password)
            currentUser = user
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func register(fullName: String, email: String, phone: String, password: String) async {
        isLoading = true
        errorMessage = nil

        do {
            let user = try await authService.register(
                fullName: fullName,
                email: email,
                phone: phone,
                password: password
            )
            currentUser = user
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func logout() {
        authService.logout()
        currentUser = nil
        isAuthenticated = false
    }
}
