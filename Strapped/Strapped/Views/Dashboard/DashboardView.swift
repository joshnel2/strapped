import SwiftUI
import MapKit

struct DashboardView: View {
    @StateObject private var dashboardVM = DashboardViewModel()
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    @State private var showJobDetail = false
    @State private var selectedJob: Job?
    @State private var showFilters = false
    @State private var selectedCategory: Job.JobCategory?

    var body: some View {
        NavigationView {
            ZStack {
                Color.strappedBlack.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Map area
                    ZStack(alignment: .top) {
                        Map(coordinateRegion: $region, annotationItems: dashboardVM.nearbyJobs) { job in
                            MapAnnotation(coordinate: CLLocationCoordinate2D(latitude: job.latitude, longitude: job.longitude)) {
                                JobMapPin(job: job) {
                                    selectedJob = job
                                    showJobDetail = true
                                }
                            }
                        }
                        .frame(height: 320)
                        .cornerRadius(StrappedRadius.lg)
                        .padding(.horizontal, StrappedSpacing.md)

                        // Overlay search bar
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.strappedGray)
                            Text("Search jobs near you...")
                                .font(StrappedFont.subheadline)
                                .foregroundColor(.strappedGray)
                            Spacer()
                            Button(action: { showFilters.toggle() }) {
                                Image(systemName: "slider.horizontal.3")
                                    .foregroundColor(.strappedGreen)
                            }
                        }
                        .padding(.horizontal, StrappedSpacing.md)
                        .frame(height: 44)
                        .background(.ultraThinMaterial)
                        .cornerRadius(StrappedRadius.full)
                        .padding(.horizontal, StrappedSpacing.lg)
                        .padding(.top, StrappedSpacing.sm)
                    }

                    // Category filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: StrappedSpacing.sm) {
                            CategoryChip(title: "All", icon: "square.grid.2x2", isSelected: selectedCategory == nil) {
                                selectedCategory = nil
                            }

                            ForEach(Job.JobCategory.allCases, id: \.self) { category in
                                CategoryChip(
                                    title: category.rawValue,
                                    icon: category.iconName,
                                    isSelected: selectedCategory == category
                                ) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding(.horizontal, StrappedSpacing.md)
                    }
                    .padding(.vertical, StrappedSpacing.md)

                    // Job list
                    ScrollView {
                        LazyVStack(spacing: StrappedSpacing.md) {
                            // Quick stats
                            HStack(spacing: StrappedSpacing.md) {
                                StatCard(title: "Available", value: "\(dashboardVM.nearbyJobs.count)", icon: "briefcase.fill")
                                StatCard(title: "Nearby", value: "0.5 mi", icon: "location.fill", color: .strappedBlue)
                            }
                            .padding(.horizontal, StrappedSpacing.md)

                            // Section header
                            HStack {
                                Text("Nearby Jobs")
                                    .font(StrappedFont.title3)
                                    .foregroundColor(.strappedWhite)
                                Spacer()
                                Button("See All") {}
                                    .font(StrappedFont.subheadline)
                                    .foregroundColor(.strappedGreen)
                            }
                            .padding(.horizontal, StrappedSpacing.md)

                            // Job cards
                            ForEach(filteredJobs) { job in
                                JobCard(job: job) {
                                    selectedJob = job
                                    showJobDetail = true
                                }
                                .padding(.horizontal, StrappedSpacing.md)
                            }
                        }
                        .padding(.bottom, StrappedSpacing.xxl)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: StrappedSpacing.sm) {
                        Image(systemName: "video.fill")
                            .foregroundColor(.strappedGreen)
                        Text("STRAPPED")
                            .font(StrappedFont.bold(18))
                            .foregroundColor(.strappedGreen)
                            .tracking(2)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {}) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "bell.fill")
                                .foregroundColor(.strappedWhite)

                            Circle()
                                .fill(Color.strappedGreen)
                                .frame(width: 8, height: 8)
                                .offset(x: 2, y: -2)
                        }
                    }
                }
            }
            .sheet(isPresented: $showJobDetail) {
                if let job = selectedJob {
                    JobDetailSheet(job: job)
                        .presentationDetents([.medium, .large])
                        .presentationDragIndicator(.visible)
                }
            }
        }
    }

    private var filteredJobs: [Job] {
        if let category = selectedCategory {
            return dashboardVM.nearbyJobs.filter { $0.category == category }
        }
        return dashboardVM.nearbyJobs
    }
}

// MARK: - Sub-components

struct JobMapPin: View {
    let job: Job
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(Color.strappedGreen)
                        .frame(width: 36, height: 36)
                        .shadow(color: Color.strappedGreen.opacity(0.4), radius: 6)

                    Image(systemName: job.category.iconName)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.strappedBlack)
                }

                // Price tag
                Text(job.formattedPay)
                    .font(StrappedFont.bold(11))
                    .foregroundColor(.strappedBlack)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.strappedGreen)
                    .cornerRadius(4)
            }
        }
    }
}

struct CategoryChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                Text(title)
                    .font(StrappedFont.footnote)
            }
            .foregroundColor(isSelected ? .strappedBlack : .strappedWhite)
            .padding(.horizontal, StrappedSpacing.md)
            .padding(.vertical, StrappedSpacing.sm)
            .background(isSelected ? Color.strappedGreen : Color.strappedDarkGray)
            .cornerRadius(StrappedRadius.full)
        }
    }
}

struct JobCard: View {
    let job: Job
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: StrappedSpacing.sm) {
                HStack {
                    // Category badge
                    HStack(spacing: 4) {
                        Image(systemName: job.category.iconName)
                            .font(.system(size: 10))
                        Text(job.category.rawValue)
                            .font(StrappedFont.caption)
                    }
                    .foregroundColor(.strappedGreen)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.strappedGreen.opacity(0.15))
                    .cornerRadius(StrappedRadius.full)

                    Spacer()

                    Text(job.formattedPay)
                        .font(StrappedFont.title2)
                        .foregroundColor(.strappedGreen)
                }

                Text(job.title)
                    .font(StrappedFont.headline)
                    .foregroundColor(.strappedWhite)
                    .lineLimit(1)

                Text(job.description)
                    .font(StrappedFont.footnote)
                    .foregroundColor(.strappedGray)
                    .lineLimit(2)

                HStack(spacing: StrappedSpacing.md) {
                    Label(job.locationName, systemImage: "mappin.circle.fill")
                        .font(StrappedFont.caption)
                        .foregroundColor(.strappedGray)

                    Label("\(job.requiredDurationMinutes) min", systemImage: "clock.fill")
                        .font(StrappedFont.caption)
                        .foregroundColor(.strappedGray)

                    Spacer()

                    Label("\(job.applicantsCount)/\(job.maxApplicants)", systemImage: "person.2.fill")
                        .font(StrappedFont.caption)
                        .foregroundColor(.strappedGray)
                }
            }
            .padding(StrappedSpacing.md)
            .background(Color.strappedCardBg)
            .cornerRadius(StrappedRadius.lg)
        }
    }
}
