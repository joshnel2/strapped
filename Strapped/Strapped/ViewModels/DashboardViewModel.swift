import SwiftUI
import Combine
import CoreLocation

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var nearbyJobs: [Job] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var userLocation: CLLocationCoordinate2D?

    private let jobService = JobService.shared

    init() {
        Task {
            await fetchNearbyJobs()
        }
    }

    func fetchNearbyJobs() async {
        isLoading = true

        do {
            let lat = userLocation?.latitude ?? 37.7749
            let lon = userLocation?.longitude ?? -122.4194
            nearbyJobs = try await jobService.fetchNearbyJobs(latitude: lat, longitude: lon)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func acceptJob(_ job: Job) async {
        isLoading = true

        do {
            let _ = try await jobService.acceptJob(id: job.id)
            // Update the local list
            if let index = nearbyJobs.firstIndex(where: { $0.id == job.id }) {
                nearbyJobs.remove(at: index)
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
