import Foundation

struct StreamDestination {
    let server: URL
    let streamKey: String

    init?(server: String, streamKey: String) {
        let address = server.trimmingCharacters(in: .whitespacesAndNewlines)
        let key = streamKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard var parts = URLComponents(string: address, encodingInvalidCharacters: false),
              let scheme = parts.scheme?.lowercased(),
              scheme == "rtmps" || scheme == "rtmp",
              let host = parts.host, !host.isEmpty,
              (1...65535).contains(parts.port ?? 1935),
              parts.user == nil, parts.password == nil,
              parts.query == nil, parts.fragment == nil,
              !parts.path.split(separator: "/").isEmpty,
              !key.isEmpty, !key.contains(where: \.isWhitespace) else { return nil }

        parts.scheme = scheme
        while parts.percentEncodedPath.hasSuffix("/") {
            parts.percentEncodedPath.removeLast()
        }
        guard let url = parts.url else { return nil }
        self.server = url
        self.streamKey = key
    }
}
