import SwiftUI

struct VerificationCompleteView: View {
    let onContinue: () -> Void
    @State private var animate = false
    @State private var showConfetti = false

    var body: some View {
        VStack(spacing: StrappedSpacing.xl) {
            Spacer()

            ZStack {
                // Background glow
                Circle()
                    .fill(Color.strappedGreen.opacity(0.2))
                    .frame(width: 200, height: 200)
                    .blur(radius: 30)
                    .scaleEffect(animate ? 1.3 : 1.0)

                // Checkmark
                ZStack {
                    Circle()
                        .fill(Color.strappedGreen)
                        .frame(width: 120, height: 120)
                        .scaleEffect(animate ? 1.0 : 0.3)

                    Image(systemName: "checkmark")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundColor(.strappedBlack)
                        .scaleEffect(animate ? 1.0 : 0.0)
                }
            }

            VStack(spacing: StrappedSpacing.md) {
                Text("You're Verified!")
                    .font(StrappedFont.largeTitle)
                    .foregroundColor(.strappedWhite)
                    .opacity(animate ? 1.0 : 0.0)

                Text("Your identity has been confirmed. You're now ready to start earning with Strapped!")
                    .font(StrappedFont.body)
                    .foregroundColor(.strappedGray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, StrappedSpacing.xl)
                    .opacity(animate ? 1.0 : 0.0)
            }

            // Quick stats
            VStack(spacing: StrappedSpacing.sm) {
                QuickInfoRow(icon: "video.fill", text: "Record with your phone strapped on")
                QuickInfoRow(icon: "dollarsign.circle", text: "Earn money for each validated recording")
                QuickInfoRow(icon: "bolt.fill", text: "Get paid instantly to your wallet")
            }
            .padding(StrappedSpacing.md)
            .background(Color.strappedCardBg)
            .cornerRadius(StrappedRadius.lg)
            .padding(.horizontal, StrappedSpacing.lg)
            .opacity(animate ? 1.0 : 0.0)

            Spacer()

            StrappedButton(title: "Start Earning", icon: "bolt.fill") {
                onContinue()
            }
            .padding(.horizontal, StrappedSpacing.lg)
            .padding(.bottom, StrappedSpacing.xxl)
            .opacity(animate ? 1.0 : 0.0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.6).delay(0.2)) {
                animate = true
            }
        }
    }
}

struct QuickInfoRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: StrappedSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.strappedGreen)
                .frame(width: 24)

            Text(text)
                .font(StrappedFont.subheadline)
                .foregroundColor(.strappedLightGray)

            Spacer()
        }
    }
}
