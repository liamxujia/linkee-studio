import SwiftUI

struct DestinationEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var destination: StreamDestination?
    @State private var address: String
    @State private var key: String

    init(destination: Binding<StreamDestination?>) {
        _destination = destination
        _address = State(initialValue: destination.wrappedValue?.server.absoluteString ?? "")
        _key = State(initialValue: destination.wrappedValue?.streamKey ?? "")
    }

    private var draft: StreamDestination? {
        StreamDestination(server: address, streamKey: key)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("rtmps://example.com/live", text: $address)
                        .keyboardType(.URL)
                        .accessibilityLabel("Server URL")
                    SecureField("Stream key", text: $key)
                } header: {
                    Text("Stream destination")
                } footer: {
                    if !address.isEmpty && !key.isEmpty && draft == nil {
                        Text("Enter an RTMP or RTMPS URL with an app path and a separate key without spaces.")
                            .foregroundStyle(.orange)
                    } else if draft?.server.scheme == "rtmp" {
                        Text("RTMP sends your key and media without encryption. Use RTMPS on public networks.")
                            .foregroundStyle(.orange)
                    } else {
                        Text("Use the server URL and stream key from your provider. Both stay in memory until you quit or clear them.")
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

                if destination != nil {
                    Button("Clear destination", role: .destructive) {
                        destination = nil
                        dismiss()
                    }
                }
            }
            .navigationTitle("Destination")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        destination = draft
                        dismiss()
                    }
                    .disabled(draft == nil)
                }
            }
        }
    }
}
