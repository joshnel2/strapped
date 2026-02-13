import Foundation

// MARK: - Network Configuration

struct APIConfig {
    // Azure backend URL — update for production
    static let baseURL = "https://strapped-api.azurewebsites.net/api/v1"

    // Azure PostgreSQL connection (used by backend, not directly by iOS)
    // Host: strapped-db.postgres.database.azure.com
    // Database: strapped_production
    // SSL Mode: require

    static let defaultTimeout: TimeInterval = 30
    static let uploadTimeout: TimeInterval = 120
}

// MARK: - API Endpoints

enum APIEndpoint {
    case login
    case register
    case profile
    case updateProfile
    case verifyFace
    case verifyID
    case verificationStatus
    case jobs
    case jobDetail(String)
    case acceptJob(String)
    case recordings
    case createRecording
    case uploadVideo(String)
    case validateRecording(String)
    case transactions
    case cashOut
    case earnings

    var path: String {
        switch self {
        case .login: return "/auth/login"
        case .register: return "/auth/register"
        case .profile: return "/users/profile"
        case .updateProfile: return "/users/profile"
        case .verifyFace: return "/verification/face"
        case .verifyID: return "/verification/id"
        case .verificationStatus: return "/verification/status"
        case .jobs: return "/jobs"
        case .jobDetail(let id): return "/jobs/\(id)"
        case .acceptJob(let id): return "/jobs/\(id)/accept"
        case .recordings: return "/recordings"
        case .createRecording: return "/recordings"
        case .uploadVideo(let id): return "/recordings/\(id)/upload"
        case .validateRecording(let id): return "/recordings/\(id)/validate"
        case .transactions: return "/transactions"
        case .cashOut: return "/transactions/cashout"
        case .earnings: return "/earnings"
        }
    }

    var method: String {
        switch self {
        case .login, .register, .verifyFace, .verifyID, .createRecording, .acceptJob, .cashOut:
            return "POST"
        case .updateProfile:
            return "PUT"
        case .uploadVideo:
            return "PUT"
        default:
            return "GET"
        }
    }

    var url: URL? {
        URL(string: APIConfig.baseURL + path)
    }
}

// MARK: - API Response

struct APIResponse<T: Codable>: Codable {
    let success: Bool
    let data: T?
    let message: String?
    let error: String?
}

struct AuthResponse: Codable {
    let token: String
    let refreshToken: String
    let user: User
}

struct PaginatedResponse<T: Codable>: Codable {
    let items: [T]
    let total: Int
    let page: Int
    let perPage: Int
    let hasMore: Bool
}

// MARK: - Network Manager

class NetworkManager {
    static let shared = NetworkManager()
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = APIConfig.defaultTimeout
        config.waitsForConnectivity = true
        session = URLSession(configuration: config)

        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.keyEncodingStrategy = .convertToSnakeCase
    }

    // MARK: - Token Management

    var authToken: String? {
        get { KeychainHelper.shared.get(key: "auth_token") }
        set {
            if let token = newValue {
                KeychainHelper.shared.save(key: "auth_token", value: token)
            } else {
                KeychainHelper.shared.delete(key: "auth_token")
            }
        }
    }

    var refreshToken: String? {
        get { KeychainHelper.shared.get(key: "refresh_token") }
        set {
            if let token = newValue {
                KeychainHelper.shared.save(key: "refresh_token", value: token)
            } else {
                KeychainHelper.shared.delete(key: "refresh_token")
            }
        }
    }

    // MARK: - Request Builder

    private func buildRequest(endpoint: APIEndpoint, body: Data? = nil) -> URLRequest? {
        guard let url = endpoint.url else { return nil }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Strapped-iOS/1.0", forHTTPHeaderField: "User-Agent")

        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body = body {
            request.httpBody = body
        }

        return request
    }

    // MARK: - Generic Request

    func request<T: Codable>(_ endpoint: APIEndpoint, body: Encodable? = nil) async throws -> T {
        var bodyData: Data?
        if let body = body {
            bodyData = try encoder.encode(AnyEncodable(body))
        }

        guard let request = buildRequest(endpoint: endpoint, body: bodyData) else {
            throw NetworkError.invalidURL
        }

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200...299:
            return try decoder.decode(T.self, from: data)
        case 401:
            throw NetworkError.unauthorized
        case 403:
            throw NetworkError.forbidden
        case 404:
            throw NetworkError.notFound
        case 422:
            let errorResponse = try? decoder.decode(APIResponse<String>.self, from: data)
            throw NetworkError.validationError(errorResponse?.message ?? "Validation failed")
        case 500...599:
            throw NetworkError.serverError
        default:
            throw NetworkError.unknown(httpResponse.statusCode)
        }
    }

    // MARK: - Upload

    func upload(endpoint: APIEndpoint, fileData: Data, mimeType: String = "video/mp4") async throws -> Data {
        guard let url = endpoint.url else { throw NetworkError.invalidURL }

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.timeoutInterval = APIConfig.uploadTimeout

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"video\"; filename=\"recording.mp4\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        body.append(fileData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

        let (data, response) = try await session.upload(for: request, from: body)

        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.uploadFailed
        }

        return data
    }
}

// MARK: - Network Errors

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case unauthorized
    case forbidden
    case notFound
    case validationError(String)
    case serverError
    case uploadFailed
    case unknown(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid request URL"
        case .invalidResponse: return "Invalid server response"
        case .unauthorized: return "Please log in again"
        case .forbidden: return "Access denied"
        case .notFound: return "Resource not found"
        case .validationError(let msg): return msg
        case .serverError: return "Server error. Please try again."
        case .uploadFailed: return "Upload failed. Check your connection."
        case .unknown(let code): return "Unexpected error (code: \(code))"
        }
    }
}

// MARK: - AnyEncodable helper

struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void

    init(_ wrapped: Encodable) {
        _encode = wrapped.encode
    }

    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}
