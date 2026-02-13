import SwiftUI
import AVFoundation
import CoreMotion

struct RecordingView: View {
    @StateObject private var recordingVM = RecordingViewModel()
    @State private var isRecording = false
    @State private var recordingTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var showPreRecordingGuide = true
    @State private var phonePositionValid = true
    @State private var showCompletionSheet = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.strappedBlack.ignoresSafeArea()

                if showPreRecordingGuide {
                    preRecordingGuide
                } else {
                    recordingInterface
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Text("Record")
                        .font(StrappedFont.title3)
                        .foregroundColor(.strappedWhite)
                }
            }
            .sheet(isPresented: $showCompletionSheet) {
                RecordingCompleteSheet(
                    duration: recordingTime,
                    estimatedEarnings: calculateEarnings()
                )
            }
        }
    }

    // MARK: - Pre-recording guide

    private var preRecordingGuide: some View {
        ScrollView {
            VStack(spacing: StrappedSpacing.xl) {
                Spacer().frame(height: StrappedSpacing.lg)

                // Animation
                ZStack {
                    Circle()
                        .fill(Color.strappedGreen.opacity(0.1))
                        .frame(width: 180, height: 180)

                    VStack(spacing: StrappedSpacing.sm) {
                        Image(systemName: "iphone")
                            .font(.system(size: 50))
                            .foregroundColor(.strappedGreen)
                            .rotationEffect(.degrees(-10))

                        Image(systemName: "person.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.strappedGreen.opacity(0.6))
                    }
                }

                VStack(spacing: StrappedSpacing.md) {
                    Text("Ready to Record?")
                        .font(StrappedFont.title)
                        .foregroundColor(.strappedWhite)

                    Text("Strap your phone on your forehead and capture hands-free first-person footage")
                        .font(StrappedFont.body)
                        .foregroundColor(.strappedGray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, StrappedSpacing.lg)
                }

                // Instructions
                VStack(alignment: .leading, spacing: StrappedSpacing.md) {
                    InstructionStep(number: "1", title: "Strap Phone to Forehead", description: "Use your headband mount to secure your phone. Camera should face forward.")
                    InstructionStep(number: "2", title: "Check Position", description: "Our gyroscope validates the phone is on your forehead, not handheld.")
                    InstructionStep(number: "3", title: "Start Recording", description: "Tap the record button. Walk naturally and explore the area.")
                    InstructionStep(number: "4", title: "Submit & Earn", description: "Stop recording when done. We'll validate and pay you.")
                }
                .padding(.horizontal, StrappedSpacing.lg)

                // Position check card
                VStack(spacing: StrappedSpacing.md) {
                    HStack {
                        Image(systemName: "gyroscope")
                            .font(.system(size: 24))
                            .foregroundColor(.strappedGreen)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Phone Position")
                                .font(StrappedFont.headline)
                                .foregroundColor(.strappedWhite)
                            Text(phonePositionValid ? "Position looks good!" : "Adjust your phone angle")
                                .font(StrappedFont.footnote)
                                .foregroundColor(phonePositionValid ? .strappedGreen : .strappedYellow)
                        }

                        Spacer()

                        Image(systemName: phonePositionValid ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .foregroundColor(phonePositionValid ? .strappedGreen : .strappedYellow)
                    }
                }
                .strappedCard()
                .padding(.horizontal, StrappedSpacing.lg)

                StrappedButton(
                    title: "Start Recording Session",
                    icon: "video.fill"
                ) {
                    withAnimation {
                        showPreRecordingGuide = false
                    }
                }
                .padding(.horizontal, StrappedSpacing.lg)

                Spacer().frame(height: StrappedSpacing.xxl)
            }
        }
    }

    // MARK: - Recording Interface

    private var recordingInterface: some View {
        VStack(spacing: 0) {
            // Camera preview placeholder
            ZStack {
                Rectangle()
                    .fill(Color.black)
                    .ignoresSafeArea(edges: .top)

                if isRecording {
                    // Live indicator
                    VStack {
                        HStack {
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(Color.strappedRed)
                                    .frame(width: 10, height: 10)

                                Text("REC")
                                    .font(StrappedFont.bold(14))
                                    .foregroundColor(.strappedRed)

                                Text(formattedTime)
                                    .font(StrappedFont.bold(14))
                                    .foregroundColor(.strappedWhite)
                                    .monospacedDigit()
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(StrappedRadius.full)

                            Spacer()

                            // Position indicator
                            HStack(spacing: 4) {
                                Image(systemName: "gyroscope")
                                    .font(.system(size: 12))
                                Text(phonePositionValid ? "OK" : "!")
                                    .font(StrappedFont.bold(12))
                            }
                            .foregroundColor(phonePositionValid ? .strappedGreen : .strappedYellow)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(StrappedRadius.full)
                        }
                        .padding(.horizontal, StrappedSpacing.md)
                        .padding(.top, StrappedSpacing.xxl)

                        Spacer()
                    }
                } else {
                    VStack(spacing: StrappedSpacing.md) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.strappedGray)

                        Text("Camera Preview")
                            .font(StrappedFont.headline)
                            .foregroundColor(.strappedGray)

                        Text("Position phone on forehead")
                            .font(StrappedFont.footnote)
                            .foregroundColor(.strappedGray.opacity(0.7))
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Controls
            VStack(spacing: StrappedSpacing.lg) {
                // Earnings estimate
                if isRecording {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Estimated Earnings")
                                .font(StrappedFont.footnote)
                                .foregroundColor(.strappedGray)
                            Text("$\(String(format: "%.2f", calculateEarnings()))")
                                .font(StrappedFont.title2)
                                .foregroundColor(.strappedGreen)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            Text("Duration")
                                .font(StrappedFont.footnote)
                                .foregroundColor(.strappedGray)
                            Text(formattedTime)
                                .font(StrappedFont.title2)
                                .foregroundColor(.strappedWhite)
                                .monospacedDigit()
                        }
                    }
                    .padding(.horizontal, StrappedSpacing.lg)
                }

                // Record button
                HStack(spacing: StrappedSpacing.xl) {
                    // Back button
                    Button(action: {
                        if isRecording {
                            stopRecording()
                        }
                        withAnimation { showPreRecordingGuide = true }
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.strappedWhite)
                            .frame(width: 50, height: 50)
                            .background(Color.strappedDarkGray)
                            .clipShape(Circle())
                    }

                    // Main record button
                    Button(action: {
                        if isRecording {
                            stopRecording()
                            showCompletionSheet = true
                        } else {
                            startRecording()
                        }
                    }) {
                        ZStack {
                            Circle()
                                .stroke(Color.strappedWhite, lineWidth: 4)
                                .frame(width: 80, height: 80)

                            if isRecording {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.strappedRed)
                                    .frame(width: 30, height: 30)
                            } else {
                                Circle()
                                    .fill(Color.strappedRed)
                                    .frame(width: 64, height: 64)
                            }
                        }
                    }

                    // Flip camera
                    Button(action: {}) {
                        Image(systemName: "camera.rotate")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.strappedWhite)
                            .frame(width: 50, height: 50)
                            .background(Color.strappedDarkGray)
                            .clipShape(Circle())
                    }
                }
            }
            .padding(.vertical, StrappedSpacing.lg)
            .background(Color.strappedBlack)
        }
    }

    // MARK: - Helpers

    private var formattedTime: String {
        let minutes = Int(recordingTime) / 60
        let seconds = Int(recordingTime) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func calculateEarnings() -> Double {
        // $0.50 per minute
        return (recordingTime / 60.0) * 0.50
    }

    private func startRecording() {
        isRecording = true
        recordingTime = 0
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            recordingTime += 1
        }
        let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
        impactFeedback.impactOccurred()
    }

    private func stopRecording() {
        isRecording = false
        timer?.invalidate()
        timer = nil
        let impactFeedback = UINotificationFeedbackGenerator()
        impactFeedback.notificationOccurred(.success)
    }
}

struct InstructionStep: View {
    let number: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: StrappedSpacing.md) {
            ZStack {
                Circle()
                    .fill(Color.strappedGreen)
                    .frame(width: 32, height: 32)
                Text(number)
                    .font(StrappedFont.bold(16))
                    .foregroundColor(.strappedBlack)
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

struct RecordingCompleteSheet: View {
    let duration: TimeInterval
    let estimatedEarnings: Double
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.strappedBlack.ignoresSafeArea()

            VStack(spacing: StrappedSpacing.xl) {
                Spacer().frame(height: StrappedSpacing.lg)

                ZStack {
                    Circle()
                        .fill(Color.strappedGreen.opacity(0.15))
                        .frame(width: 120, height: 120)

                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.strappedGreen)
                }

                Text("Recording Complete!")
                    .font(StrappedFont.title)
                    .foregroundColor(.strappedWhite)

                // Stats
                HStack(spacing: StrappedSpacing.lg) {
                    VStack(spacing: 4) {
                        Text(String(format: "%02d:%02d", Int(duration) / 60, Int(duration) % 60))
                            .font(StrappedFont.title2)
                            .foregroundColor(.strappedWhite)
                            .monospacedDigit()
                        Text("Duration")
                            .font(StrappedFont.footnote)
                            .foregroundColor(.strappedGray)
                    }

                    Rectangle()
                        .fill(Color.strappedGray.opacity(0.3))
                        .frame(width: 1, height: 40)

                    VStack(spacing: 4) {
                        Text(String(format: "$%.2f", estimatedEarnings))
                            .font(StrappedFont.title2)
                            .foregroundColor(.strappedGreen)
                        Text("Est. Earnings")
                            .font(StrappedFont.footnote)
                            .foregroundColor(.strappedGray)
                    }
                }
                .padding(StrappedSpacing.lg)
                .background(Color.strappedCardBg)
                .cornerRadius(StrappedRadius.lg)

                Text("Your recording is being uploaded and validated. You'll be notified once it's approved and payment is processed.")
                    .font(StrappedFont.subheadline)
                    .foregroundColor(.strappedGray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, StrappedSpacing.xl)

                Spacer()

                StrappedButton(title: "Submit Recording", icon: "arrow.up.circle.fill") {
                    dismiss()
                }
                .padding(.horizontal, StrappedSpacing.lg)

                StrappedButton(title: "Discard", style: .destructive) {
                    dismiss()
                }
                .padding(.horizontal, StrappedSpacing.lg)

                Spacer().frame(height: StrappedSpacing.xxl)
            }
        }
    }
}
