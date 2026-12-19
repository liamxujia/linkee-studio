import AVFoundation
import HaishinKit
import Observation

@MainActor @Observable
final class Camera: MTHKViewRepresentable.PreviewSource {
    enum State {
        case off, starting, denied, unavailable, previewing, stopping
    }

    let mixer = MediaMixer()
    private(set) var state: State = .off
    private(set) var isMuted = false
    private(set) var position: AVCaptureDevice.Position = .back
    private var operation: Task<Void, Never>?

    var isBusy: Bool { operation != nil }

    nonisolated func connect(to view: MTHKView) {
        Task { await mixer.addOutput(view) }
    }

    func start() {
        guard !isBusy, state != .previewing, state != .stopping else { return }
        state = .starting
        operation = Task {
            defer { operation = nil }
            guard await AVCaptureDevice.requestAccess(for: .video),
                  !Task.isCancelled,
                  await AVCaptureDevice.requestAccess(for: .audio) else {
                if !Task.isCancelled { state = .denied }
                return
            }
            guard !Task.isCancelled else { return }
            guard let microphone = AVCaptureDevice.default(for: .audio) else {
                state = .unavailable
                return
            }
            do {
                let session = AVAudioSession.sharedInstance()
                try session.setCategory(.playAndRecord, mode: .videoRecording, options: [.defaultToSpeaker])
                try session.setActive(true)
                await mixer.setSessionPreset(.hd1280x720)
                try await selectCamera(position)
                try await mixer.attachAudio(microphone)
                try Task.checkCancellation()
                await mixer.startRunning()
                if !Task.isCancelled { state = .previewing }
            } catch {
                if !Task.isCancelled {
                    await releaseDevices()
                    state = .unavailable
                }
            }
        }
    }

    func flip() {
        guard state == .previewing, !isBusy else { return }
        operation = Task {
            defer { operation = nil }
            let next: AVCaptureDevice.Position = position == .back ? .front : .back
            do {
                try await selectCamera(next)
                position = next
            } catch {
                // Replacing an input detaches the old camera before opening the new one.
                guard !Task.isCancelled else { return }
                do {
                    try await selectCamera(position)
                } catch {
                    await releaseDevices()
                    if !Task.isCancelled { state = .unavailable }
                }
            }
        }
    }

    func toggleMute() {
        guard state == .previewing, !isBusy else { return }
        operation = Task {
            defer { operation = nil }
            var settings = await mixer.audioMixerSettings
            settings.isMuted = !isMuted
            await mixer.setAudioMixerSettings(settings)
            isMuted = settings.isMuted
        }
    }

    func stop() {
        guard state == .previewing || state == .starting else { return }
        state = .stopping
        let pending = operation
        pending?.cancel()
        Task {
            await pending?.value
            await releaseDevices()
            state = .off
        }
    }

    private func selectCamera(_ position: AVCaptureDevice.Position) async throws {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position) else {
            throw CocoaError(.featureUnsupported)
        }
        try await mixer.attachVideo(device)
        await mixer.setVideoOrientation(.portrait)
        try await mixer.setFrameRate(30)
    }

    private func releaseDevices() async {
        await mixer.stopRunning()
        try? await mixer.attachAudio(nil)
        try? await mixer.attachVideo(nil)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
