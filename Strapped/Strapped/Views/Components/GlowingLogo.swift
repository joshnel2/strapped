import SwiftUI

struct GlowingLogo: View {
    var size: CGFloat = 80
    @State private var glowAnimation = false

    var body: some View {
        ZStack {
            // Glow effect
            Circle()
                .fill(Color.strappedGreen.opacity(0.3))
                .frame(width: size * 1.5, height: size * 1.5)
                .blur(radius: 20)
                .scaleEffect(glowAnimation ? 1.2 : 0.9)

            // Main icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.strappedGreen, Color.strappedGreenDark],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: size, height: size)

                Image(systemName: "video.fill")
                    .font(.system(size: size * 0.35, weight: .bold))
                    .foregroundColor(.strappedBlack)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                glowAnimation = true
            }
        }
    }
}
