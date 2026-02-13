import Foundation
import CoreLocation

struct Recording: Codable, Identifiable {
    let id: String
    var userId: String
    var title: String
    var description: String
    var durationSeconds: Int
    var videoURL: String?
    var thumbnailURL: String?
    var status: RecordingStatus
    var earnings: Double
    var latitude: Double?
    var longitude: Double?
    var locationName: String?
    var gyroscopeValidated: Bool
    var foreheadPositionConfirmed: Bool
    var createdAt: Date
    var completedAt: Date?

    enum RecordingStatus: String, Codable {
        case pending = "pending"
        case recording = "recording"
        case uploading = "uploading"
        case processing = "processing"
        case validated = "validated"
        case rejected = "rejected"
        case paid = "paid"
    }

    var formattedDuration: String {
        let minutes = durationSeconds / 60
        let seconds = durationSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var formattedEarnings: String {
        String(format: "$%.2f", earnings)
    }

    static var placeholder: Recording {
        Recording(
            id: "rec_placeholder",
            userId: "usr_placeholder",
            title: "Downtown Walk",
            description: "Recording a walk through downtown",
            durationSeconds: 320,
            videoURL: nil,
            thumbnailURL: nil,
            status: .validated,
            earnings: 15.00,
            latitude: 37.7749,
            longitude: -122.4194,
            locationName: "San Francisco, CA",
            gyroscopeValidated: true,
            foreheadPositionConfirmed: true,
            createdAt: Date(),
            completedAt: Date()
        )
    }
}
