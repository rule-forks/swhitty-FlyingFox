import FlyingFox
import FlyingSocks
import Foundation

/// One server of this process on a Unix socket, so that no run waits for a free port.
final class Server: @unchecked Sendable {
    let path: String
    let log: Log

    static let shared: Server = {
        let server = Server()
        server.start()
        return server
    }()

    private init() {
        path = NSTemporaryDirectory() + "same-ff-\(ProcessInfo.processInfo.processIdentifier).sock"
        log = Log()
    }

    private func start() {
        unlink(path)
        let server = HTTPServer(
            address: sockaddr_un.unix(path: path),
            timeout: 8,
            logger: log,
            handler: Handler()
        )
        _ = Task.detached { try await server.run() }
        do {
            try waited { try await server.waitUntilListening() }
        } catch {
            fatalError("the server did not start: \(error)")
        }
    }
}

/// Keeps what the server says went wrong.
final class Log: Logging, @unchecked Sendable {
    private let lock = NSLock()
    private var errors: [String] = []

    func take() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        let taken = errors
        errors = []
        return taken
    }

    private func keep(_ text: String) {
        lock.lock()
        defer { lock.unlock() }
        errors.append(text.range(of: "error: ").map { String(text[$0.upperBound...]) } ?? text)
    }

    func logDebug(_ debug: @autoclosure () -> String) {}
    func logInfo(_ info: @autoclosure () -> String) {}
    func logWarning(_ warning: @autoclosure () -> String) { keep(warning()) }
    func logError(_ error: @autoclosure () -> String) { keep(error()) }
    func logCritical(_ critical: @autoclosure () -> String) { keep(critical()) }
}

/// Echoes every frame of a client, masked as the first byte of its payload says, and says why it stopped.
struct Echo: WSHandler {
    func makeFrames(for client: AsyncThrowingStream<WSFrame, any Error>) async throws -> AsyncStream<WSFrame> {
        AsyncStream { continuation in
            Task {
                do {
                    for try await frame in client {
                        var answer = frame
                        if let first = frame.payload.first, first % 2 == 0 {
                            answer.mask = .init(m1: first, m2: first &+ 1, m3: first &* 3, m4: 0xFF &- first)
                        }
                        // every opcode a program can give, not only the four bits that a client can send
                        if frame.payload.count % 5 == 0 { answer.opcode = .init(frame.payload.last ?? 0) }
                        continuation.yield(answer)
                        if frame.opcode == .close { break }
                    }
                } catch {
                    continuation.yield(
                        WSFrame(fin: true, opcode: .text, mask: nil, payload: Data(error.localizedDescription.utf8))
                    )
                }
                continuation.finish()
            }
        }
    }
}

struct Handler: HTTPHandler {
    static let statuses: [Int: HTTPStatusCode] = Dictionary(Reading.statuses.map { ($0.code, $0) }, uniquingKeysWith: { first, _ in first })

    func handleRequest(_ request: HTTPRequest) async throws -> HTTPResponse {
        switch request.path {
        case "/echo":
            return try await WebSocketHTTPHandler(handler: Echo()).handleRequest(request)
        case "/messages":
            return try await WebSocketHTTPHandler(handler: MessageFrameWSHandler(handler: EchoWSMessageHandler()))
                .handleRequest(request)
        case "/status":
            let code = request.query.first.flatMap { Int($0.value) } ?? 0
            return HTTPResponse(statusCode: Self.statuses[code] ?? HTTPStatusCode(code, phrase: "x"))
        default:
            var seen = "method \(request.method.rawValue.debugDescription)\n"
            seen += "version \(request.version.rawValue.debugDescription)\n"
            seen += "path \(request.path.debugDescription)\n"
            seen += "query \(request.query.map { "\($0.name.debugDescription)=\($0.value.debugDescription)" })\n"
            seen += request.headers.map { "header \($0.key.rawValue.debugDescription) \($0.value.debugDescription)" }.sorted().joined(separator: "\n")
            do {
                seen += "\nbody \(try await Array(request.bodyData))"
            } catch {
                seen += "\nbody refused \(error.localizedDescription)"
            }
            return HTTPResponse(statusCode: .ok, body: Data(seen.utf8))
        }
    }
}
