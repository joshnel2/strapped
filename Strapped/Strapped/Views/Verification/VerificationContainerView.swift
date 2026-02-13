import SwiftUI

struct VerificationContainerView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var verificationVM = VerificationViewModel()
    @State private var currentStep: VerificationStep = .intro

    enum VerificationStep {
        case intro
        case faceCapture
        case idCapture
        case review
        case complete
    }

    var body: some View {
        ZStack {
            Color.strappedBlack.ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress bar
                VerificationProgressBar(currentStep: currentStep)
                    .padding(.top, StrappedSpacing.md)
                    .padding(.horizontal, StrappedSpacing.lg)

                switch currentStep {
                case .intro:
                    VerificationIntroView {
                        withAnimation { currentStep = .faceCapture }
                    }

                case .faceCapture:
                    FaceVerificationView(verificationVM: verificationVM) {
                        withAnimation { currentStep = .idCapture }
                    }

                case .idCapture:
                    IDVerificationView(verificationVM: verificationVM) {
                        withAnimation { currentStep = .review }
                    }

                case .review:
                    VerificationReviewView(verificationVM: verificationVM) {
                        withAnimation { currentStep = .complete }
                    }

                case .complete:
                    VerificationCompleteView {
                        appState.currentFlow = .main
                    }
                }
            }
        }
    }
}

struct VerificationProgressBar: View {
    let currentStep: VerificationContainerView.VerificationStep

    private var progress: CGFloat {
        switch currentStep {
        case .intro: return 0.0
        case .faceCapture: return 0.25
        case .idCapture: return 0.5
        case .review: return 0.75
        case .complete: return 1.0
        }
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.strappedDarkGray)
                    .frame(height: 4)

                Capsule()
                    .fill(Color.strappedGreen)
                    .frame(width: geometry.size.width * progress, height: 4)
                    .animation(.easeInOut(duration: 0.4), value: progress)
            }
        }
        .frame(height: 4)
    }
}
