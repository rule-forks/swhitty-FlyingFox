import FlyingFox
import Foundation

enum Reading {
    /// The answer of an operation to an input of another kind.
    static let other = "-"

    static func request(_ path: String, query: String = "") -> HTTPRequest {
        HTTPRequest(
            method: .GET,
            version: .http11,
            target: .init(path: path, query: query),
            headers: HTTPHeaders(),
            body: HTTPBodySequence()
        )
    }

    static func target(_ input: Request) throws -> String {
        guard case .path(let path, _) = input.kind else { return other }
        let request = request(path)
        return "path \(request.path.debugDescription) query \(request.query.map { "\($0.name)=\($0.value)" })"
    }

    /// A folder to serve, with a file beside it that no request may reach. Its texts are the same in both processes.
    static let root: URL = {
        let base = URL(fileURLWithPath: NSTemporaryDirectory() + "same-ff-\(ProcessInfo.processInfo.processIdentifier)")
        let files = [
            "secret": "SECRET beside the folder", "rootsecret": "SECRET beside the folder", "root/secretfolder": "inside secretfolder",
            "root/index.html": "inside index", "root/a/b": "inside a b", "root/a/a": "inside a a", "root/b": "inside b",
            "root/secret": "inside secret", "root/root/a": "inside root a", "root/files/a": "inside files a", "root/é": "inside é",
            "root/a b": "inside a space b", "root/a;x": "inside a;x", "root/...": "inside dots", "root/%2e%2e": "inside encoded",
        ]
        for (name, text) in files {
            let file = base.appendingPathComponent(name)
            do {
                try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
                try Data(text.utf8).write(to: file)
            } catch {
                fatalError("the folder to serve could not be made: \(error)")
            }
        }
        return base.appendingPathComponent("root")
    }()

    static func file(_ input: Request) throws -> String {
        guard case .path(let path, let mount) = input.kind else { return other }
        let handler = DirectoryHTTPHandler(root: root, serverPath: mount)
        let made = request(path)
        // the path as it is, without what making a request from a target removes
        var written = made
        written.path = path
        let direct = written
        return try waited {
            var found: [String] = []
            for request in [made, direct] {
                let response = try await handler.handleRequest(request)
                do {
                    let body = try await response.bodyData
                    found.append("\(response.statusCode.code) \(String(decoding: body, as: UTF8.self).debugDescription) \(response.headers[.contentType] ?? "")")
                } catch {
                    found.append("\(response.statusCode.code) no body")
                }
            }
            return found.joined(separator: "; as written: ")
        }
    }

    /// The response without its Date, with the bytes that do not print as numbers.
    static func shown(_ bytes: [UInt8]) -> String {
        var text = String(decoding: bytes, as: UTF8.self)
        if let start = text.range(of: "\r\nDate: "), let end = text[start.upperBound...].range(of: "\r\n") {
            text.removeSubrange(start.lowerBound..<end.lowerBound)
        }
        return text.debugDescription
    }

    static func errors() -> String { Server.shared.log.take().map(\.debugDescription).joined(separator: ", ") }

    static func wire(_ input: Request) throws -> String {
        let bytes: [UInt8]
        switch input.kind {
        case .wire(let sent): bytes = sent
        case .status(let code): bytes = Array("GET /status?code=\(code) HTTP/1.1\r\n\r\n".utf8)
        default: return other
        }
        _ = Server.shared.log.take()
        let client = try Client(path: Server.shared.path)
        client.send(bytes)
        client.finishSending()
        let answer = client.receiveAll()
        return "\(shown(answer)) errors [\(errors())]"
    }

    static func handshake(_ input: Request) throws -> String {
        guard case .handshake(let method, let headers) = input.kind else { return other }
        var fields = HTTPHeaders()
        for (name, value) in headers { fields[HTTPHeader(name)] = value }
        let request = HTTPRequest(
            method: HTTPMethod(method),
            version: .http11,
            target: .init(path: "/", query: ""),
            headers: fields,
            body: HTTPBodySequence()
        )
        let handler = WebSocketHTTPHandler(handler: Echo())
        return try waited {
            let response = try await handler.handleRequest(request)
            var seen = "\(response.statusCode.code) \(response.statusCode.phrase)"
            seen += response.headers.map { "\n\($0.key.rawValue): \($0.value)" }.sorted().joined()
            if case .httpBody = response.payload {
                seen += "\n" + String(decoding: try await response.bodyData, as: UTF8.self)
            }
            return seen
        }
    }

    static func upgrade(_ path: String) -> [UInt8] {
        Array(
            "GET \(path) HTTP/1.1\r\nHost: localhost\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==\r\nSec-WebSocket-Version: 13\r\n\r\n"
                .utf8
        )
    }

    static func frames(_ input: Request) throws -> String {
        guard case .frames(let frames) = input.kind else { return other }
        _ = Server.shared.log.take()
        let client = try Client(path: Server.shared.path)
        client.send(upgrade("/echo") + frames.flatMap(\.bytes))
        client.finishSending()
        let answer = client.receiveAll()
        return "\(answer.count) \(shown(answer)) \(numbers(answer)) errors [\(errors())]"
    }

    static func messages(_ input: Request) throws -> String {
        guard case .messages(let frames) = input.kind else { return other }
        _ = Server.shared.log.take()
        let client = try Client(path: Server.shared.path)
        client.send(upgrade("/messages"))
        var answer: [UInt8] = []
        while !answer.suffix(4).elementsEqual("\r\n\r\n".utf8), let more = client.receive() { answer += more }
        client.send(frames.flatMap(\.bytes))
        // a pong or a part of a message has no answer, so the end of the input is what the server waits for
        let last = frames[frames.count - 1].first
        let silent = last & 0x80 == 0 || (frames.count == 1 && last & 0x0F == 0xA)
        if !silent, let more = client.receive() { answer += more }
        client.finishSending()
        answer = client.receiveAll(after: answer)
        return "\(shown(answer)) \(numbers(answer)) errors [\(errors())]"
    }

    /// The bytes after the head of the response, which hold the frames.
    static func numbers(_ answer: [UInt8]) -> String {
        guard let end = answer.indices.dropLast(3).first(where: { answer[$0..<($0 + 4)].elementsEqual("\r\n\r\n".utf8) }) else { return "" }
        return "\(Array(answer[(end + 4)...]))"
    }

    static func closing(_ input: Request) throws -> String {
        guard case .closing(let code, let reason) = input.kind else { return other }
        let made = WSFrame.close(code: WSCloseCode(code, reason: reason))
        let written = WSFrame.close(message: reason)
        return "\(made.opcode.rawValue) \(made.fin) \(Array(made.payload)); \(written.opcode.rawValue) \(Array(written.payload))"
    }

    static let statuses: [HTTPStatusCode] = [
        .continue, .switchingProtocols, .earlyHints, .ok, .created, .accepted, .nonAuthoritativeInformation, .noContent,
        .resetContent, .partialContent, .multipleChoice, .movedPermanently, .found, .seeOther, .notModified, .useProxy, .unused,
        .temporaryRedirect, .permanentRedirect, .badRequest, .unauthorized, .paymentRequired, .forbidden, .notFound,
        .methodNotAllowed, .notAcceptable, .proxyAuthenticationRequired, .requestTimeout, .conflict, .gone, .lengthRequired,
        .preconditionFailed, .payloadTooLarge, .uriTooLong, .unsupportedMediaType, .rangeNotSatisfiable, .expectationFailed,
        .teapot, .misdirectedRequest, .unprocessableContent, .locked, .failedDependency, .tooEarly, .upgradeRequired,
        .preconditionRequired, .tooManyRequests, .requestHeaderFieldsTooLarge, .unavailableForLegalReasons, .internalServerError,
        .notImplemented, .badGateway, .serviceUnavailable, .gatewayTimeout, .httpVersionNotSupported, .variantAlsoNegotiates,
        .notExtended, .networkAuthenticationRequired,
    ]

    static func named(_ input: Request) throws -> String {
        guard case .named = input.kind else { return other }
        var values = statuses.map { "\($0.code) \($0.phrase)" }
        let codes: [WSCloseCode] = [
            .normalClosure, .goingAway, .protocolError, .unsupportedData, .noStatusReceived, .abnormalClosure, .invalidFramePayload,
            .policyViolation, .messageTooBig, .mandatoryExtensionMissing, .internalServerError, .serviceRestart, .tryAgainLater,
            .badGateway, .tlsHandshakeFailure,
        ]
        values += codes.map { "\($0.code) \($0.reason)" }
        let opcodes: [WSFrame.Opcode] = [.continuation, .text, .binary, .close, .ping, .pong]
        values += opcodes.map { "\($0.rawValue)" }
        let headers: [HTTPHeader] = [
            .acceptRanges, .authorization, .cacheControl, .cookie, .connection, .contentDisposition, .contentEncoding,
            .contentLength, .contentRange, .contentType, .date, .eTag, .host, .ifModifiedSince, .ifNoneMatch, .lastModified,
            .location, .range, .setCookie, .transferEncoding, .upgrade, .webSocketAccept, .webSocketKey, .webSocketVersion,
            .xForwardedFor,
        ]
        values += headers.map(\.rawValue)
        let methods: [HTTPMethod] = [.GET, .POST, .PUT, .DELETE, .PATCH, .HEAD, .OPTIONS, .CONNECT, .TRACE]
        values += methods.map(\.rawValue)
        values.append(HTTPMethod.allMethods.stringValue)
        return values.joined(separator: "\n")
    }
}
