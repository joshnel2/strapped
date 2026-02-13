import SwiftUI

struct VerificationReviewView: View {
    @ObservedObject var verificationVM: VerificationViewModel
    let onComplete: () -> Void

    @State private var isSubmitting = false
    @State private var progress: Double = 0

    var body: some View {
        VStack(spacing: StrappedSpacing.xl) {
            Spacer()

            if isSubmitting {
                // Submitting state
                VStack(spacing: StrappedSpacing.lg) {
                    ZStack {
                        Circle()
                            .stroke(Color.strappedDarkGray, lineWidth: 6)
                            .frame(width: 120, height: 120)

                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(Color.strappedGreen, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                            .frame(width: 120, height: 120)
                            .rotationEffect(.degrees(-90))

                        Image(systemName: "arrow.up.doc.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.strappedGreen)
                    }

                    Text("Submitting Verification...")
                        .font(StrappedFont.title3)
                        .foregroundColor(.strappedWhite)

                    Text("This usually takes less than a minute")
                        .font(StrappedFont.subheadline)
                        .foregroundColor(.strappedGray)
                }
            } else {
                // Review summary
                VStack(spacing: StrappedSpacing.lg) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 60))
                        .foregroundColor(.strappedGreen)

                    Text("Review & Submit")
                        .font(StrappedFont.title)
                        .foregroundColor(.strappedWhite)

                    Text("Please review your verification details before submitting")
                        .font(StrappedFont.body)
                        .foregroundColor(.strappedGray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, StrappedSpacing.lg)
                }

                VStack(spacing: StrappedSpacing.md) {
                    ReviewItem(
                        title: "Face Photo",
                        status: verificationVM.faceCaptured ? "Captured" : "Missing",
                        isComplete: verificationVM.faceCaptured
                    )

                    ReviewItem(
                        title: "ID Type",
                        status: verificationVM.idType ?? "Not selected",
                        isComplete: verificationVM.idCaptured
                    )

                    ReviewItem(
                        title: "ID Front",
                        status: verificationVM.idFrontData != nil ? "Captured" : "Missing",
                        isComplete: verificationVM.idFrontData != nil
                    )

                    ReviewItem(
                        title: "ID Back",
                        status: verificationVM.idBackData != nil ? "Captured" : "N/A",
                        isComplete: verificationVM.idBackData != nil
                    )
                }
                .padding(.horizontal, StrappedSpacing.lg)
            }

            Spacer()

            if !isSubmitting {
                StrappedButton(title: "Submit Verification", icon: "paperplane.fill") {
                    isSubmitting = true
                    // Simulate upload progress
                    Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
                        progress += 0.02
                        if progress >= 1.0 {
                            timer.invalidate()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                onComplete()
                            }
                        }
                    }
                }
                .padding(.horizontal, StrappedSpacing.lg)
            }

            Spacer().frame(height: StrappedSpacing.xxl)
        }
    }
}

struct ReviewItem: View {
    let title: String
    let status: String
    let isComplete: Bool

    var body: some View {
        HStack {
            Image(systemName: isComplete ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(isComplete ? .strappedGreen : .strappedRed)

            Text(title)
                .font(StrappedFont.headline)
                .foregroundColor(.strappedWhite)

            Spacer()

            Text(status)
                .font(StrappedFont.subheadline)
                .foregroundColor(isComplete ? .strappedGreen : .strappedGray)
        }
        .padding(StrappedSpacing.md)
        .background(Color.strappedCardBg)
        .cornerRadius(StrappedRadius.md)
    }
}
