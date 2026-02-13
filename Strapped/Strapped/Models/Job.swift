import Foundation

struct Job: Codable, Identifiable {
    let id: String
    var title: String
    var description: String
    var requiredDurationMinutes: Int
    var payAmount: Double
    var bonusAmount: Double?
    var latitude: Double
    var longitude: Double
    var locationName: String
    var radiusMeters: Double
    var status: JobStatus
    var category: JobCategory
    var postedBy: String
    var applicantsCount: Int
    var maxApplicants: Int
    var requirements: [String]
    var createdAt: Date
    var expiresAt: Date

    enum JobStatus: String, Codable {
        case open = "open"
        case inProgress = "in_progress"
        case completed = "completed"
        case expired = "expired"
        case cancelled = "cancelled"
    }

    enum JobCategory: String, Codable, CaseIterable {
        case event = "Event Coverage"
        case survey = "Street Survey"
        case tourism = "Tourism"
        case review = "Business Review"
        case content = "Content Creation"
        case inspection = "Site Inspection"
        case other = "Other"

        var iconName: String {
            switch self {
            case .event: return "music.note"
            case .survey: return "chart.bar"
            case .tourism: return "airplane"
            case .review: return "star"
            case .content: return "video"
            case .inspection: return "building.2"
            case .other: return "ellipsis.circle"
            }
        }
    }

    var formattedPay: String {
        String(format: "$%.2f", payAmount)
    }

    var distanceText: String {
        // Placeholder — real distance would be calculated from user location
        "0.5 mi"
    }

    var isExpired: Bool {
        expiresAt < Date()
    }

    static var placeholder: Job {
        Job(
            id: "job_placeholder",
            title: "Record Downtown Festival",
            description: "Walk through the downtown music festival and capture the atmosphere. Keep your phone strapped to your forehead for the entire duration.",
            requiredDurationMinutes: 30,
            payAmount: 25.00,
            bonusAmount: 5.00,
            latitude: 37.7749,
            longitude: -122.4194,
            locationName: "Union Square, SF",
            radiusMeters: 500,
            status: .open,
            category: .event,
            postedBy: "EventCo Inc.",
            applicantsCount: 3,
            maxApplicants: 10,
            requirements: ["Must be on foot", "Min 720p quality", "Steady pace"],
            createdAt: Date(),
            expiresAt: Calendar.current.date(byAdding: .day, value: 2, to: Date())!
        )
    }
}
