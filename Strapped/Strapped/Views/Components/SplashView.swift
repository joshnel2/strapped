import SwiftUI

struct SplashView: View {
    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0
    @State private var textOpacity: Double = 0

    var body: some View {
        ZStack {
            Color.strappedBlack.ignoresSafeArea()

            VStack(spacing: StrappedSpacing.lg) {
                GlowingLogo(size: 120)
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)

                VStack(spacing: StrappedSpacing.xs) {
                    Text("STRAPPED")
                        .font(StrappedFont.bold(42))
                        .foregroundColor(.strappedGreen)
                        .tracking(6)

                    Text("Get paid to record")
                        .font(StrappedFont.medium(16))
                        .foregroundColor(.strappedGray)
                }
                .opacity(textOpacity)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }
            withAnimation(.easeIn(duration: 0.6).delay(0.4)) {
                textOpacity = 1.0
            }
        }
    }
}
