import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var appState: AppState
    @State private var showSettings = false
    @State private var showEditProfile = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.strappedBlack.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: StrappedSpacing.lg) {
                        // Profile header
                        VStack(spacing: StrappedSpacing.md) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.strappedGreen, Color.strappedGreenDark],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 100, height: 100)

                                Text(initials)
                                    .font(StrappedFont.bold(36))
                                    .foregroundColor(.strappedBlack)
                            }

                            Text(authViewModel.currentUser?.fullName ?? "User")
                                .font(StrappedFont.title2)
                                .foregroundColor(.strappedWhite)

                            Text(authViewModel.currentUser?.email ?? "")
                                .font(StrappedFont.subheadline)
                                .foregroundColor(.strappedGray)

                            // Verification badge
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(.strappedGreen)
                                Text("Verified")
                                    .font(StrappedFont.footnote)
                                    .foregroundColor(.strappedGreen)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.strappedGreen.opacity(0.15))
                            .cornerRadius(StrappedRadius.full)

                            // Rating
                            HStack(spacing: 4) {
                                ForEach(0..<5, id: \.self) { star in
                                    Image(systemName: star < Int(authViewModel.currentUser?.rating ?? 4) ? "star.fill" : "star")
                                        .font(.system(size: 14))
                                        .foregroundColor(.strappedYellow)
                                }
                                Text(String(format: "%.1f", authViewModel.currentUser?.rating ?? 4.8))
                                    .font(StrappedFont.subheadline)
                                    .foregroundColor(.strappedWhite)
                            }
                        }
                        .padding(.top, StrappedSpacing.lg)

                        // Stats
                        HStack(spacing: StrappedSpacing.md) {
                            ProfileStat(title: "Recordings", value: "\(authViewModel.currentUser?.totalRecordings ?? 42)")
                            ProfileStat(title: "Earned", value: "$\(String(format: "%.0f", authViewModel.currentUser?.totalEarnings ?? 1250))")
                            ProfileStat(title: "Rating", value: String(format: "%.1f", authViewModel.currentUser?.rating ?? 4.8))
                        }
                        .padding(.horizontal, StrappedSpacing.md)

                        // Menu sections
                        VStack(spacing: StrappedSpacing.sm) {
                            ProfileMenuSection(title: "Account") {
                                ProfileMenuItem(icon: "person.circle", title: "Edit Profile", color: .strappedGreen) {
                                    showEditProfile = true
                                }
                                ProfileMenuItem(icon: "creditcard", title: "Payment Methods", color: .strappedBlue) {}
                                ProfileMenuItem(icon: "bell", title: "Notifications", color: .strappedYellow) {}
                                ProfileMenuItem(icon: "lock.shield", title: "Privacy & Security", color: .strappedGreen) {}
                            }

                            ProfileMenuSection(title: "Recording") {
                                ProfileMenuItem(icon: "video.badge.checkmark", title: "My Recordings", color: .strappedGreen) {}
                                ProfileMenuItem(icon: "chart.line.uptrend.xyaxis", title: "Performance", color: .strappedBlue) {}
                                ProfileMenuItem(icon: "gear.badge.checkmark", title: "Recording Settings", color: .strappedGray) {}
                            }

                            ProfileMenuSection(title: "Support") {
                                ProfileMenuItem(icon: "questionmark.circle", title: "Help Center", color: .strappedBlue) {}
                                ProfileMenuItem(icon: "bubble.left", title: "Contact Us", color: .strappedGreen) {}
                                ProfileMenuItem(icon: "doc.text", title: "Terms of Service", color: .strappedGray) {}
                                ProfileMenuItem(icon: "hand.raised", title: "Privacy Policy", color: .strappedGray) {}
                            }
                        }
                        .padding(.horizontal, StrappedSpacing.md)

                        // Sign out
                        StrappedButton(title: "Sign Out", icon: "arrow.right.square", style: .destructive) {
                            authViewModel.logout()
                            appState.currentFlow = .auth
                        }
                        .padding(.horizontal, StrappedSpacing.md)

                        // App version
                        Text("Strapped v1.0.0")
                            .font(StrappedFont.caption)
                            .foregroundColor(.strappedGray)

                        Spacer().frame(height: StrappedSpacing.xxl)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Text("Profile")
                        .font(StrappedFont.title3)
                        .foregroundColor(.strappedWhite)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(.strappedGray)
                    }
                }
            }
        }
    }

    private var initials: String {
        let name = authViewModel.currentUser?.fullName ?? "U"
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].prefix(1))\(parts[1].prefix(1))"
        }
        return String(name.prefix(2)).uppercased()
    }
}

struct ProfileStat: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(StrappedFont.title2)
                .foregroundColor(.strappedWhite)
            Text(title)
                .font(StrappedFont.caption)
                .foregroundColor(.strappedGray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, StrappedSpacing.md)
        .background(Color.strappedCardBg)
        .cornerRadius(StrappedRadius.lg)
    }
}

struct ProfileMenuSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(StrappedFont.headline)
                .foregroundColor(.strappedGray)
                .padding(.horizontal, StrappedSpacing.md)
                .padding(.bottom, StrappedSpacing.sm)

            VStack(spacing: 1) {
                content
            }
            .background(Color.strappedCardBg)
            .cornerRadius(StrappedRadius.lg)
        }
    }
}

struct ProfileMenuItem: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: StrappedSpacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color)
                    .frame(width: 28)

                Text(title)
                    .font(StrappedFont.body)
                    .foregroundColor(.strappedWhite)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.strappedGray)
            }
            .padding(StrappedSpacing.md)
        }
    }
}
