import Testing
@testable import LinkeeStudio

struct StreamDestinationTests {
    @Test func normalizesServerWithoutChangingSignedKey() throws {
        let destination = try #require(StreamDestination(
            server: " RTMPS://example.org:443/live/region/ ",
            streamKey: " channel?sig=A%2Fb+z&time=42\n"
        ))
        #expect(destination.server.absoluteString == "rtmps://example.org:443/live/region")
        #expect(destination.streamKey == "channel?sig=A%2Fb+z&time=42")
    }

    @Test func supportsLocalIngest() throws {
        let destination = try #require(StreamDestination(server: "rtmp://127.0.0.1:1935/live", streamKey: "studio"))
        #expect(destination.server.host == "127.0.0.1")
    }

    @Test(arguments: [
        "", "example.org/live", "https://example.org/live", "rtmp:///live", "rtmp://example.org/",
        "rtmp://example.org:0/live", "rtmp://example.org:65536/live", "rtmp://bad host/live",
        "rtmps://user:pass@example.org/live", "rtmp://example.org/live?key=demo", "rtmp://example.org/live#test"
    ])
    func rejectsInvalidOrSensitiveServer(_ address: String) {
        #expect(StreamDestination(server: address, streamKey: "studio") == nil)
    }

    @Test(arguments: ["", "  ", "key\nextra", "two words"])
    func rejectsMalformedKeys(_ key: String) {
        #expect(StreamDestination(server: "rtmps://example.org/live", streamKey: key) == nil)
    }
}
