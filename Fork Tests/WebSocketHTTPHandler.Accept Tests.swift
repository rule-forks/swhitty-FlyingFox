import FlyingFox
import Foundation
import Testing

@Suite
struct `WebSocketHTTPHandler.Accept Tests` {
    private func answer(key: String) async throws -> HTTPResponse {
        let headers: HTTPHeaders = [
            .host: "server.example.com",
            .upgrade: "websocket",
            .connection: "Upgrade",
            .webSocketKey: key,
            .webSocketVersion: "13",
        ]
        let handler = WebSocketHTTPHandler(handler: MessageFrameWSHandler(handler: EchoWSMessageHandler()))
        return try await handler.handleRequest(
            HTTPRequest(
                method: .GET,
                version: .http11,
                target: .init(path: "/chat", query: ""),
                headers: headers,
                body: .init(data: .init())
            )
        )
    }

    @Test
    func `the example of RFC 6455 section 1.3 gets its accept value`() async throws {
        let response = try await answer(key: "dGhlIHNhbXBsZSBub25jZQ==")
        #expect(response.statusCode == .switchingProtocols)
        #expect(response.headers[.webSocketAccept] == "s3pPLMBiTxaQ9kYGzzhZRbK+xOo=")
    }

    @Test(arguments: ["", "abc", "dGhlIHNhbXBsZSBub25jZQ"])
    func `a key that is not 16 bytes in base64 is refused`(key: String) async throws {
        let response = try await answer(key: key)
        #expect(response.statusCode == .badRequest)
    }
}
