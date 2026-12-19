import Foundation
import HaishinKit
import Observation
import RTMPHaishinKit

@MainActor @Observable
final class Broadcast {
    enum Phase: Equatable {
        case idle, connecting, live(Date), stopping
    }

    private(set) var phase: Phase = .idle
    var errorMessage: String?
    private var task: Task<Void, Never>?

    func start(to destination: StreamDestination, mixer: MediaMixer) {
        guard phase == .idle else { return }
        phase = .connecting
        errorMessage = nil
        task = Task {
            let connection = RTMPConnection()
            let stream = RTMPStream(connection: connection)
            let connectionEvents = await connection.status
            let streamEvents = await stream.status
            do {
                try Task.checkCancellation()
                try await stream.setVideoSettings(VideoCodecSettings(
                    videoSize: CGSize(width: 720, height: 1280),
                    bitRate: 2_000_000,
                    expectedFrameRate: 30
                ))
                try await connect(connection, to: destination.server)
                try Task.checkCancellation()
                _ = try await stream.publish(destination.streamKey)
                try Task.checkCancellation()
                await mixer.addOutput(stream)
                try Task.checkCancellation()
                phase = .live(Date())
                await waitForDisconnect(connectionEvents, streamEvents)
                if !Task.isCancelled {
                    errorMessage = "The stream disconnected. Check your network before going live again."
                }
            } catch {
                if !Task.isCancelled {
                    errorMessage = "Could not start the broadcast. Check your server, stream key and connection."
                }
            }
            phase = .stopping
            await mixer.removeOutput(stream)
            try? await connection.close()
            phase = .idle
            task = nil
        }
    }

    func stop() {
        guard let task else { return }
        phase = .stopping
        task.cancel()
    }

    private func connect(_ connection: RTMPConnection, to server: URL) async throws {
        // A TCP peer can accept the connection without ever completing the RTMP handshake.
        let deadline = Task {
            try await Task.sleep(for: .seconds(18))
            try await connection.close()
        }
        defer { deadline.cancel() }
        _ = try await withTaskCancellationHandler {
            try Task.checkCancellation()
            return try await connection.connect(server.absoluteString)
        } onCancel: {
            Task { try? await connection.close() }
        }
    }

    private func waitForDisconnect(_ events: AsyncStream<RTMPStatus>...) async {
        await withTaskGroup(of: Void.self) { group in
            for source in events {
                group.addTask {
                    for await event in source {
                        if event.level == "error" ||
                            event.code == RTMPConnection.Code.connectClosed.rawValue ||
                            event.code == RTMPStream.Code.unpublishSuccess.rawValue {
                            break
                        }
                    }
                }
            }
            await group.next()
            group.cancelAll()
        }
    }
}
