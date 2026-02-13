import SwiftUI
import Combine
import AVFoundation
import CoreMotion

@MainActor
class RecordingViewModel: ObservableObject {
    @Published var isRecording = false
    @Published var currentRecording: Recording?
    @Published var recordingDuration: TimeInterval = 0
    @Published var isPhoneOnForehead = false
    @Published var gyroData: CMGyroData?
    @Published var isUploading = false
    @Published var uploadProgress: Double = 0
    @Published var pastRecordings: [Recording] = []
    @Published var errorMessage: String?

    private let recordingService = RecordingService.shared
    private let motionManager = CMMotionManager()
    private var timer: Timer?

    init() {
        Task {
            await fetchRecordings()
        }
    }

    func startRecording(latitude: Double, longitude: Double) async {
        do {
            let recording = try await recordingService.createRecording(
                jobId: nil,
                latitude: latitude,
                longitude: longitude
            )
            currentRecording = recording
            isRecording = true
            recordingDuration = 0

            startMotionTracking()
            startTimer()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func stopRecording() {
        isRecording = false
        stopMotionTracking()
        stopTimer()
    }

    func submitRecording(videoData: Data) async {
        guard let recording = currentRecording else { return }

        isUploading = true
        uploadProgress = 0

        do {
            // Simulate progress
            for i in 1...10 {
                try await Task.sleep(nanoseconds: 200_000_000)
                uploadProgress = Double(i) / 10.0
            }

            try await recordingService.uploadVideo(recordingId: recording.id, videoData: videoData)
            isUploading = false
            currentRecording = nil
        } catch {
            errorMessage = error.localizedDescription
            isUploading = false
        }
    }

    func fetchRecordings() async {
        do {
            pastRecordings = try await recordingService.fetchRecordings()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Motion Tracking (Forehead Detection)

    private func startMotionTracking() {
        guard motionManager.isGyroAvailable else { return }

        motionManager.gyroUpdateInterval = 0.1
        motionManager.startGyroUpdates(to: .main) { [weak self] data, error in
            guard let data = data else { return }
            self?.gyroData = data

            // Check if phone orientation suggests forehead mounting
            // When on forehead: phone is roughly vertical with screen facing forward
            // Rotation rate should be minimal (person walking, not waving phone)
            let rotationThreshold = 2.0
            let isStable = abs(data.rotationRate.x) < rotationThreshold &&
                           abs(data.rotationRate.y) < rotationThreshold &&
                           abs(data.rotationRate.z) < rotationThreshold

            DispatchQueue.main.async {
                self?.isPhoneOnForehead = isStable
            }
        }
    }

    private func stopMotionTracking() {
        motionManager.stopGyroUpdates()
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                self?.recordingDuration += 1
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}
