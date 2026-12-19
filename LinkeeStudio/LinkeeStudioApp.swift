import HaishinKit
import SwiftUI

@main
struct LinkeeStudioApp: App {
    var body: some Scene {
        WindowGroup {
            StudioView()
                .preferredColorScheme(.dark)
        }
    }
}

private struct StudioView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var camera = Camera()
    @State private var broadcast = Broadcast()
    @State private var destination: StreamDestination?
    @State private var editingDestination = false
    @State private var confirmingStop = false

    private let coral = Color(red: 1, green: 0.32, blue: 0.28)

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "waveform.circle.fill")
                    .foregroundStyle(coral)
                Text("Linkee Studio").font(.headline)
                Spacer()
                status.font(.caption.bold().monospacedDigit())
            }
            .padding(.horizontal, 4)

            ZStack {
                Color(white: 0.085)
                MTHKViewRepresentable(previewSource: camera, videoGravity: .resizeAspect)
                    .opacity(camera.state == .previewing ? 1 : 0)
                viewfinder
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

            Button {
                editingDestination = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "antenna.radiowaves.left.and.right")
                    Text(destination?.server.host ?? "Set stream destination").lineLimit(1)
                    Spacer()
                    if broadcast.phase == .idle { Image(systemName: "chevron.right").font(.caption) }
                }
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
            }
            .disabled(broadcast.phase != .idle)
            .tint(.white)

            HStack(spacing: 14) {
                control(camera.isMuted ? "Unmute" : "Mute", icon: camera.isMuted ? "mic.slash.fill" : "mic.fill") {
                    camera.toggleMute()
                }
                broadcastButton
                    .font(.headline)
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                    .tint(coral)
                    .foregroundStyle(.black)
                    .controlSize(.large)
                control("Flip camera", icon: "arrow.triangle.2.circlepath.camera.fill") {
                    camera.flip()
                }
            }
        }
        .padding(16)
        .background(Color(white: 0.035).ignoresSafeArea())
        .sheet(isPresented: $editingDestination) {
            DestinationEditor(destination: $destination)
        }
        .alert("Broadcast interrupted", isPresented: Binding(
            get: { broadcast.errorMessage != nil },
            set: { if !$0 { broadcast.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(broadcast.errorMessage ?? "")
        }
        .onChange(of: camera.state) { _, state in
            if state != .previewing { broadcast.stop() }
        }
        .onChange(of: broadcast.phase) { _, phase in
            UIApplication.shared.isIdleTimerDisabled = phase != .idle
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                broadcast.stop()
                camera.stop()
                UIApplication.shared.isIdleTimerDisabled = false
            }
        }
    }

    @ViewBuilder private var status: some View {
        switch broadcast.phase {
        case .live(let start):
            HStack(spacing: 6) {
                Label("LIVE", systemImage: "circle.fill")
                Text(start, style: .timer).fixedSize()
            }
            .foregroundStyle(coral)
        case .connecting: Text("CONNECTING")
        case .stopping: Text("STOPPING")
        case .idle: Text(camera.state == .previewing ? "PREVIEW" : "OFFLINE").foregroundStyle(.secondary)
        }
    }

    @ViewBuilder private var viewfinder: some View {
        switch camera.state {
        case .off:
            VStack(spacing: 18) {
                Image(systemName: "viewfinder").font(.system(size: 48, weight: .thin)).foregroundStyle(coral)
                Text("Preview your shot").font(.title2.bold())
                Text("Camera and microphone stay local until you go live.")
                    .font(.subheadline).foregroundStyle(.secondary)
                Button("Enable preview") { camera.start() }
                    .buttonStyle(.bordered).buttonBorderShape(.capsule).tint(.white)
            }
            .multilineTextAlignment(.center)
            .padding(28)
        case .starting, .stopping:
            ProgressView()
        case .denied:
            ContentUnavailableView {
                Label("Access needed", systemImage: "video.slash")
            } description: {
                Text("Allow camera and microphone access in Settings to preview and stream.")
            } actions: {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                }
                Button("Try again") { camera.start() }
            }
        case .unavailable:
            ContentUnavailableView {
                Label("Camera unavailable", systemImage: "video.slash")
            } description: {
                Text("Use an iPhone with a camera and microphone available.")
            } actions: {
                Button("Try again") { camera.start() }
            }
        case .previewing:
            VStack {
                HStack {
                    Text("720p  ·  30 fps").font(.caption.monospaced().bold())
                        .padding(10).background(.black.opacity(0.6), in: Capsule())
                    Spacer()
                    if broadcast.phase == .idle {
                        Button("Close preview", systemImage: "xmark") { camera.stop() }
                            .labelStyle(.iconOnly).frame(width: 44, height: 44)
                            .background(.black.opacity(0.6), in: Circle()).tint(.white)
                    }
                }
                Spacer()
            }
            .padding(12)
        }
    }

    @ViewBuilder private var broadcastButton: some View {
        switch broadcast.phase {
        case .idle:
            Button {
                if let destination {
                    broadcast.start(to: destination, mixer: camera.mixer)
                } else {
                    editingDestination = true
                }
            } label: {
                Text(destination == nil ? "Set destination" : "Go live").frame(maxWidth: .infinity)
            }
            .disabled(camera.state != .previewing || camera.isBusy)
        case .connecting:
            Button { broadcast.stop() } label: { Text("Cancel").frame(maxWidth: .infinity) }
        case .live:
            Button { confirmingStop = true } label: { Text("End stream").frame(maxWidth: .infinity) }
                .confirmationDialog("End this broadcast?", isPresented: $confirmingStop) {
                    Button("End stream", role: .destructive) { broadcast.stop() }
                }
        case .stopping:
            ProgressView().frame(maxWidth: .infinity)
        }
    }

    private func control(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title3)
                .frame(width: 54, height: 54)
                .background(.white.opacity(0.12), in: Circle())
        }
        .accessibilityLabel(title)
        .tint(.white)
        .disabled(camera.state != .previewing || camera.isBusy)
    }
}
