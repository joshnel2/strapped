import SwiftUI
import AVFoundation

struct FaceVerificationView: View {
    @ObservedObject var verificationVM: VerificationViewModel
    let onComplete: () -> Void

    @State private var isCameraActive = false
    @State private var capturedImage: UIImage?
    @State private var showInstructions = true
    @State private var faceDetected = false

    var body: some View {
        VStack(spacing: StrappedSpacing.lg) {
            // Header
            VStack(spacing: StrappedSpacing.sm) {
                Text("Face Verification")
                    .font(StrappedFont.title2)
                    .foregroundColor(.strappedWhite)

                Text("Position your face in the oval and take a photo")
                    .font(StrappedFont.subheadline)
                    .foregroundColor(.strappedGray)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, StrappedSpacing.lg)

            Spacer()

            // Camera preview area
            ZStack {
                // Camera background
                RoundedRectangle(cornerRadius: StrappedRadius.xl)
                    .fill(Color.strappedDarkGray)
                    .frame(width: 280, height: 360)

                if let captured = capturedImage {
                    Image(uiImage: captured)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 280, height: 360)
                        .clipShape(RoundedRectangle(cornerRadius: StrappedRadius.xl))
                } else {
                    // Camera placeholder with face guide
                    VStack(spacing: StrappedSpacing.md) {
                        if isCameraActive {
                            // Simulated camera view
                            ZStack {
                                Color.black
                                    .frame(width: 280, height: 360)
                                    .clipShape(RoundedRectangle(cornerRadius: StrappedRadius.xl))

                                // Face oval guide
                                Ellipse()
                                    .stroke(
                                        faceDetected ? Color.strappedGreen : Color.strappedWhite.opacity(0.5),
                                        style: StrokeStyle(lineWidth: 3, dash: faceDetected ? [] : [10, 5])
                                    )
                                    .frame(width: 180, height: 240)

                                if !faceDetected {
                                    VStack {
                                        Image(systemName: "face.dashed")
                                            .font(.system(size: 40))
                                            .foregroundColor(.strappedWhite.opacity(0.5))

                                        Text("Position face here")
                                            .font(StrappedFont.footnote)
                                            .foregroundColor(.strappedWhite.opacity(0.5))
                                    }
                                } else {
                                    Image(systemName: "face.smiling")
                                        .font(.system(size: 60))
                                        .foregroundColor(.strappedGreen)
                                }
                            }
                        } else {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.strappedGray)

                            Text("Tap to activate camera")
                                .font(StrappedFont.subheadline)
                                .foregroundColor(.strappedGray)
                        }
                    }
                }
            }
            .onTapGesture {
                if !isCameraActive {
                    isCameraActive = true
                    // Simulate face detection after delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        withAnimation { faceDetected = true }
                    }
                }
            }

            // Capture / retake buttons
            if capturedImage != nil {
                HStack(spacing: StrappedSpacing.md) {
                    StrappedButton(title: "Retake", style: .secondary) {
                        capturedImage = nil
                        faceDetected = false
                    }

                    StrappedButton(title: "Use Photo", icon: "checkmark") {
                        verificationVM.faceCaptured = true
                        onComplete()
                    }
                }
                .padding(.horizontal, StrappedSpacing.lg)
            } else if isCameraActive && faceDetected {
                StrappedButton(title: "Capture Photo", icon: "camera.fill") {
                    // Simulate capture
                    capturedImage = UIImage(systemName: "person.crop.circle.fill")
                    verificationVM.faceImageData = Data()
                }
                .padding(.horizontal, StrappedSpacing.lg)
            }

            Spacer()

            // Tips
            HStack(spacing: StrappedSpacing.sm) {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.strappedYellow)
                    .font(.system(size: 14))
                Text("Good lighting and a neutral expression work best")
                    .font(StrappedFont.footnote)
                    .foregroundColor(.strappedGray)
            }
            .padding(.bottom, StrappedSpacing.xl)
        }
    }
}
