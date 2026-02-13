import SwiftUI
import MapKit

struct JobDetailSheet: View {
    let job: Job
    @Environment(\.dismiss) private var dismiss
    @State private var isAccepting = false

    var body: some View {
        ZStack {
            Color.strappedBlack.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: StrappedSpacing.lg) {
                    // Header with price
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: StrappedSpacing.xs) {
                            HStack(spacing: 4) {
                                Image(systemName: job.category.iconName)
                                    .font(.system(size: 12))
                                Text(job.category.rawValue)
                                    .font(StrappedFont.caption)
                            }
                            .foregroundColor(.strappedGreen)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.strappedGreen.opacity(0.15))
                            .cornerRadius(StrappedRadius.full)

                            Text(job.title)
                                .font(StrappedFont.title)
                                .foregroundColor(.strappedWhite)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            Text(job.formattedPay)
                                .font(StrappedFont.bold(32))
                                .foregroundColor(.strappedGreen)

                            if let bonus = job.bonusAmount {
                                Text("+$\(String(format: "%.2f", bonus)) bonus")
                                    .font(StrappedFont.footnote)
                                    .foregroundColor(.strappedYellow)
                            }
                        }
                    }
                    .padding(.horizontal, StrappedSpacing.lg)
                    .padding(.top, StrappedSpacing.lg)

                    // Mini map
                    Map(coordinateRegion: .constant(
                        MKCoordinateRegion(
                            center: CLLocationCoordinate2D(latitude: job.latitude, longitude: job.longitude),
                            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                        )
                    ))
                    .frame(height: 150)
                    .cornerRadius(StrappedRadius.lg)
                    .padding(.horizontal, StrappedSpacing.lg)
                    .allowsHitTesting(false)

                    // Location & time info
                    HStack(spacing: StrappedSpacing.lg) {
                        InfoPill(icon: "mappin.circle.fill", text: job.locationName, color: .strappedBlue)
                        InfoPill(icon: "clock.fill", text: "\(job.requiredDurationMinutes) min", color: .strappedGreen)
                        InfoPill(icon: "person.2.fill", text: "\(job.applicantsCount)/\(job.maxApplicants)", color: .strappedYellow)
                    }
                    .padding(.horizontal, StrappedSpacing.lg)

                    // Description
                    VStack(alignment: .leading, spacing: StrappedSpacing.sm) {
                        Text("Description")
                            .font(StrappedFont.headline)
                            .foregroundColor(.strappedWhite)

                        Text(job.description)
                            .font(StrappedFont.body)
                            .foregroundColor(.strappedGray)
                            .lineSpacing(4)
                    }
                    .padding(.horizontal, StrappedSpacing.lg)

                    // Requirements
                    VStack(alignment: .leading, spacing: StrappedSpacing.sm) {
                        Text("Requirements")
                            .font(StrappedFont.headline)
                            .foregroundColor(.strappedWhite)

                        ForEach(job.requirements, id: \.self) { req in
                            HStack(spacing: StrappedSpacing.sm) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(.strappedGreen)
                                Text(req)
                                    .font(StrappedFont.subheadline)
                                    .foregroundColor(.strappedGray)
                            }
                        }
                    }
                    .padding(.horizontal, StrappedSpacing.lg)

                    // Posted by
                    HStack {
                        Circle()
                            .fill(Color.strappedDarkGray)
                            .frame(width: 40, height: 40)
                            .overlay(
                                Image(systemName: "building.2")
                                    .foregroundColor(.strappedGray)
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            Text(job.postedBy)
                                .font(StrappedFont.headline)
                                .foregroundColor(.strappedWhite)
                            Text("Posted by")
                                .font(StrappedFont.caption)
                                .foregroundColor(.strappedGray)
                        }

                        Spacer()
                    }
                    .padding(StrappedSpacing.md)
                    .background(Color.strappedCardBg)
                    .cornerRadius(StrappedRadius.lg)
                    .padding(.horizontal, StrappedSpacing.lg)

                    Spacer().frame(height: StrappedSpacing.md)

                    // Accept button
                    StrappedButton(
                        title: "Accept Job",
                        icon: "bolt.fill",
                        isLoading: isAccepting
                    ) {
                        isAccepting = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            isAccepting = false
                            dismiss()
                        }
                    }
                    .padding(.horizontal, StrappedSpacing.lg)

                    StrappedButton(
                        title: "Save for Later",
                        icon: "bookmark",
                        style: .outline
                    ) {
                        dismiss()
                    }
                    .padding(.horizontal, StrappedSpacing.lg)

                    Spacer().frame(height: StrappedSpacing.xxl)
                }
            }
        }
    }
}

struct InfoPill: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
            Text(text)
                .font(StrappedFont.caption)
                .foregroundColor(.strappedGray)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, StrappedSpacing.sm)
        .background(Color.strappedCardBg)
        .cornerRadius(StrappedRadius.md)
    }
}
