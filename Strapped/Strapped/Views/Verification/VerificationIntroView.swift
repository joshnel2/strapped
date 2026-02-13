import SwiftUI

struct VerificationIntroView: View {
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: StrappedSpacing.xl) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color.strappedGreen.opacity(0.1))
                    .frame(width: 160, height: 160)

                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 70, weight: .bold))
                    .foregroundColor(.strappedGreen)
            }

            VStack(spacing: StrappedSpacing.md) {
                Text("Verify Your Identity")
                    .font(StrappedFont.title)
                    .foregroundColor(.strappedWhite)
                    .multilineTextAlignment(.center)

                Text("To ensure safety and trust in the Strapped community, we need to verify your identity. This only takes a few minutes.")
                    .font(StrappedFont.body)
                    .foregroundColor(.strappedGray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, StrappedSpacing.lg)
            }

            VStack(alignment: .leading, spacing: StrappedSpacing.md) {
                VerificationStepRow(
                    icon: "faceid",
                    title: "Face Verification",
                    description: "Take a selfie to confirm your identity"
                )

                VerificationStepRow(
                    icon: "creditcard",
                    title: "Government ID",
                    description: "Upload a photo of your valid ID"
                )

                VerificationStepRow(
                    icon: "clock",
                    title: "Quick Review",
                    description: "Usually verified within minutes"
                )
            }
            .padding(.horizontal, StrappedSpacing.xl)

            Spacer()

            StrappedButton(title: "Start Verification", icon: "arrow.right") {
                onContinue()
            }
            .padding(.horizontal, StrappedSpacing.lg)
            .padding(.bottom, StrappedSpacing.xxl)
        }
    }
}

struct VerificationStepRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: StrappedSpacing.md) {
            ZStack {
                Circle()
                    .fill(Color.strappedGreen.opacity(0.15))
                    .frame(width: 44, height: 44)

                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.strappedGreen)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(StrappedFont.headline)
                    .foregroundColor(.strappedWhite)

                Text(description)
                    .font(StrappedFont.footnote)
                    .foregroundColor(.strappedGray)
            }
        }
    }
}
