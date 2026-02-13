import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentPage = 0

    let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "video.fill",
            title: "Strap Up & Record",
            description: "Mount your phone on your forehead and capture real, first-person footage that brands and businesses pay for.",
            color: .strappedGreen
        ),
        OnboardingPage(
            icon: "location.fill",
            title: "Find Jobs Near You",
            description: "Browse available recording gigs on the map — just like finding a ride. Accept jobs, go to the location, and start recording.",
            color: .strappedGreenLight
        ),
        OnboardingPage(
            icon: "dollarsign.circle.fill",
            title: "Get Paid Instantly",
            description: "Once your recording is validated, earnings hit your wallet. Cash out anytime to your bank or PayPal.",
            color: .strappedYellow
        ),
        OnboardingPage(
            icon: "checkmark.shield.fill",
            title: "Verified & Trusted",
            description: "Complete face & ID verification to unlock all features. Our AI validates recordings so you get paid fast.",
            color: .strappedBlue
        )
    ]

    var body: some View {
        ZStack {
            Color.strappedBlack.ignoresSafeArea()

            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    Button("Skip") {
                        withAnimation {
                            appState.currentFlow = .auth
                        }
                    }
                    .font(StrappedFont.medium(16))
                    .foregroundColor(.strappedGray)
                    .padding(.trailing, StrappedSpacing.lg)
                    .padding(.top, StrappedSpacing.md)
                }

                Spacer()

                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Page indicator
                HStack(spacing: StrappedSpacing.sm) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Capsule()
                            .fill(currentPage == index ? Color.strappedGreen : Color.strappedGray.opacity(0.3))
                            .frame(width: currentPage == index ? 24 : 8, height: 8)
                            .animation(.spring(), value: currentPage)
                    }
                }
                .padding(.bottom, StrappedSpacing.xl)

                // Action button
                StrappedButton(
                    title: currentPage == pages.count - 1 ? "Get Started" : "Next",
                    icon: currentPage == pages.count - 1 ? "arrow.right" : nil
                ) {
                    if currentPage == pages.count - 1 {
                        withAnimation {
                            appState.currentFlow = .auth
                        }
                    } else {
                        withAnimation {
                            currentPage += 1
                        }
                    }
                }
                .padding(.horizontal, StrappedSpacing.lg)
                .padding(.bottom, StrappedSpacing.xxl)
            }
        }
    }
}

struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
    let color: Color
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var animate = false

    var body: some View {
        VStack(spacing: StrappedSpacing.xl) {
            ZStack {
                Circle()
                    .fill(page.color.opacity(0.15))
                    .frame(width: 180, height: 180)
                    .blur(radius: 10)

                Circle()
                    .fill(page.color.opacity(0.1))
                    .frame(width: 140, height: 140)

                Image(systemName: page.icon)
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(page.color)
                    .scaleEffect(animate ? 1.0 : 0.7)
            }
            .padding(.bottom, StrappedSpacing.md)

            VStack(spacing: StrappedSpacing.md) {
                Text(page.title)
                    .font(StrappedFont.title)
                    .foregroundColor(.strappedWhite)
                    .multilineTextAlignment(.center)

                Text(page.description)
                    .font(StrappedFont.body)
                    .foregroundColor(.strappedGray)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, StrappedSpacing.xl)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                animate = true
            }
        }
    }
}
