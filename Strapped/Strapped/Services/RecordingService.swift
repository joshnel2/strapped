import Foundation

class RecordingService {
    static let shared = RecordingService()
    private let network = NetworkManager.shared

    private init() {}

    func createRecording(jobId: String?, latitude: Double, longitude: Double) async throws -> Recording {
        try await Task.sleep(nanoseconds: 500_000_000)

        return Recording(
            id: "rec_\(UUID().uuidString.prefix(8))",
            userId: "usr_current",
            title: "New Recording",
            description: "",
            durationSeconds: 0,
            videoURL: nil,
            thumbnailURL: nil,
            status: .recording,
            earnings: 0,
            latitude: latitude,
            longitude: longitude,
            locationName: "Current Location",
            gyroscopeValidated: true,
            foreheadPositionConfirmed: true,
            createdAt: Date(),
            completedAt: nil
        )
    }

    func uploadVideo(recordingId: String, videoData: Data) async throws {
        // In production, uploads to Azure Blob Storage
        try await Task.sleep(nanoseconds: 2_000_000_000)
    }

    func fetchRecordings() async throws -> [Recording] {
        try await Task.sleep(nanoseconds: 800_000_000)
        return Self.mockRecordings
    }

    func validateRecording(id: String) async throws -> Recording {
        try await Task.sleep(nanoseconds: 1_000_000_000)
        return Recording.placeholder
    }

    // MARK: - Mock Data

    static let mockRecordings: [Recording] = [
        Recording(
            id: "rec_001",
            userId: "usr_current",
            title: "Downtown Festival Walk",
            description: "Captured the downtown music festival",
            durationSeconds: 1820,
            videoURL: nil,
            thumbnailURL: nil,
            status: .validated,
            earnings: 25.00,
            latitude: 37.7849,
            longitude: -122.4094,
            locationName: "Union Square, SF",
            gyroscopeValidated: true,
            foreheadPositionConfirmed: true,
            createdAt: Calendar.current.date(byAdding: .day, value: -1, to: Date())!,
            completedAt: Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        ),
        Recording(
            id: "rec_002",
            userId: "usr_current",
            title: "Park Nature Walk",
            description: "Walking tour through Golden Gate Park",
            durationSeconds: 2700,
            videoURL: nil,
            thumbnailURL: nil,
            status: .paid,
            earnings: 35.00,
            latitude: 37.7694,
            longitude: -122.4862,
            locationName: "Golden Gate Park",
            gyroscopeValidated: true,
            foreheadPositionConfirmed: true,
            createdAt: Calendar.current.date(byAdding: .day, value: -3, to: Date())!,
            completedAt: Calendar.current.date(byAdding: .day, value: -3, to: Date())!
        ),
        Recording(
            id: "rec_003",
            userId: "usr_current",
            title: "Market Street Survey",
            description: "Street survey recording",
            durationSeconds: 1500,
            videoURL: nil,
            thumbnailURL: nil,
            status: .processing,
            earnings: 18.00,
            latitude: 37.7749,
            longitude: -122.4180,
            locationName: "Market Street",
            gyroscopeValidated: true,
            foreheadPositionConfirmed: true,
            createdAt: Date(),
            completedAt: nil
        )
    ]
}
