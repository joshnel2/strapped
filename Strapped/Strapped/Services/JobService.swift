import Foundation

class JobService {
    static let shared = JobService()
    private let network = NetworkManager.shared

    private init() {}

    func fetchNearbyJobs(latitude: Double, longitude: Double, radiusKm: Double = 10) async throws -> [Job] {
        // In production, calls Azure backend which queries PostgreSQL
        // For development, return mock data
        try await Task.sleep(nanoseconds: 800_000_000)

        return Self.mockJobs
    }

    func fetchJobDetail(id: String) async throws -> Job {
        try await Task.sleep(nanoseconds: 500_000_000)
        return Self.mockJobs.first ?? Job.placeholder
    }

    func acceptJob(id: String) async throws -> Job {
        try await Task.sleep(nanoseconds: 1_000_000_000)
        var job = Job.placeholder
        // Mutate to in-progress (simulated)
        return job
    }

    // MARK: - Mock Data

    static let mockJobs: [Job] = [
        Job(
            id: "job_001",
            title: "Record Downtown Music Festival",
            description: "Walk through the downtown music festival and capture the atmosphere with your forehead camera. Cover all main stages and food areas.",
            requiredDurationMinutes: 30,
            payAmount: 25.00,
            bonusAmount: 5.00,
            latitude: 37.7849,
            longitude: -122.4094,
            locationName: "Union Square, SF",
            radiusMeters: 500,
            status: .open,
            category: .event,
            postedBy: "EventCo Inc.",
            applicantsCount: 3,
            maxApplicants: 10,
            requirements: ["Walk all areas", "Min 720p", "Steady pace"],
            createdAt: Date(),
            expiresAt: Calendar.current.date(byAdding: .day, value: 2, to: Date())!
        ),
        Job(
            id: "job_002",
            title: "Restaurant Row Review Walk",
            description: "Walk down restaurant row capturing storefronts, menus, and ambiance. Great for food content creation.",
            requiredDurationMinutes: 20,
            payAmount: 15.00,
            bonusAmount: nil,
            latitude: 37.7749,
            longitude: -122.4194,
            locationName: "North Beach, SF",
            radiusMeters: 300,
            status: .open,
            category: .review,
            postedBy: "FoodieApp",
            applicantsCount: 1,
            maxApplicants: 5,
            requirements: ["Cover at least 10 restaurants", "Include menu boards"],
            createdAt: Date(),
            expiresAt: Calendar.current.date(byAdding: .day, value: 3, to: Date())!
        ),
        Job(
            id: "job_003",
            title: "Golden Gate Park Nature Walk",
            description: "Capture a first-person walking tour through Golden Gate Park. Focus on trails, gardens, and scenic spots.",
            requiredDurationMinutes: 45,
            payAmount: 35.00,
            bonusAmount: 10.00,
            latitude: 37.7694,
            longitude: -122.4862,
            locationName: "Golden Gate Park",
            radiusMeters: 1000,
            status: .open,
            category: .tourism,
            postedBy: "SF Tourism Board",
            applicantsCount: 5,
            maxApplicants: 8,
            requirements: ["Full park loop", "Narrate if possible", "Daylight hours only"],
            createdAt: Date(),
            expiresAt: Calendar.current.date(byAdding: .day, value: 5, to: Date())!
        ),
        Job(
            id: "job_004",
            title: "Construction Site Progress",
            description: "Record a walkthrough of the new development site for progress documentation. Safety gear provided on site.",
            requiredDurationMinutes: 15,
            payAmount: 20.00,
            bonusAmount: nil,
            latitude: 37.7849,
            longitude: -122.3994,
            locationName: "SoMa District",
            radiusMeters: 200,
            status: .open,
            category: .inspection,
            postedBy: "BuildCo Group",
            applicantsCount: 0,
            maxApplicants: 3,
            requirements: ["Wear safety gear", "Cover all floors", "10+ min recording"],
            createdAt: Date(),
            expiresAt: Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        ),
        Job(
            id: "job_005",
            title: "Street Survey: Market Street",
            description: "Walk down Market Street recording pedestrian traffic, storefronts, and street conditions for urban planning data.",
            requiredDurationMinutes: 25,
            payAmount: 18.00,
            bonusAmount: 3.00,
            latitude: 37.7749,
            longitude: -122.4180,
            locationName: "Market Street",
            radiusMeters: 800,
            status: .open,
            category: .survey,
            postedBy: "CityData Research",
            applicantsCount: 2,
            maxApplicants: 6,
            requirements: ["Walk full length", "Both sides of street", "Normal walking pace"],
            createdAt: Date(),
            expiresAt: Calendar.current.date(byAdding: .day, value: 4, to: Date())!
        )
    ]
}
