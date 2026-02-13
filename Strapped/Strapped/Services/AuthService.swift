import Foundation

// MARK: - Auth Request DTOs

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct RegisterRequest: Codable {
    let fullName: String
    let email: String
    let phoneNumber: String
    let password: String
}

// MARK: - Auth Service

class AuthService {
    static let shared = AuthService()
    private let network = NetworkManager.shared

    private init() {}

    func login(email: String, password: String) async throws -> User {
        let body = LoginRequest(email: email, password: password)

        // In production, this calls the Azure backend
        // For now, return a mock user for development
        let mockUser = User(
            id: "usr_\(UUID().uuidString.prefix(8))",
            email: email,
            fullName: "Strapped User",
            phoneNumber: "+1234567890",
            profileImageURL: nil,
            hasCompletedOnboarding: true,
            isVerified: false,
            verificationStatus: .none,
            totalEarnings: 0,
            availableBalance: 0,
            rating: 5.0,
            totalRecordings: 0,
            createdAt: Date(),
            updatedAt: Date()
        )

        // Simulate network delay
        try await Task.sleep(nanoseconds: 1_500_000_000)

        // Store mock token
        network.authToken = "mock_token_\(UUID().uuidString)"
        network.refreshToken = "mock_refresh_\(UUID().uuidString)"

        // Save user locally
        saveUser(mockUser)

        return mockUser
    }

    func register(fullName: String, email: String, phone: String, password: String) async throws -> User {
        let body = RegisterRequest(fullName: fullName, email: email, phoneNumber: phone, password: password)

        // In production, this calls the Azure backend
        let mockUser = User(
            id: "usr_\(UUID().uuidString.prefix(8))",
            email: email,
            fullName: fullName,
            phoneNumber: phone,
            profileImageURL: nil,
            hasCompletedOnboarding: true,
            isVerified: false,
            verificationStatus: .none,
            totalEarnings: 0,
            availableBalance: 0,
            rating: 5.0,
            totalRecordings: 0,
            createdAt: Date(),
            updatedAt: Date()
        )

        try await Task.sleep(nanoseconds: 2_000_000_000)

        network.authToken = "mock_token_\(UUID().uuidString)"
        network.refreshToken = "mock_refresh_\(UUID().uuidString)"

        saveUser(mockUser)

        return mockUser
    }

    func logout() {
        network.authToken = nil
        network.refreshToken = nil
        UserDefaults.standard.removeObject(forKey: "cached_user")
    }

    func getCurrentUser() -> User? {
        guard let data = UserDefaults.standard.data(forKey: "cached_user") else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(User.self, from: data)
    }

    func isLoggedIn() -> Bool {
        return network.authToken != nil
    }

    private func saveUser(_ user: User) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(user) {
            UserDefaults.standard.set(data, forKey: "cached_user")
        }
    }
}
