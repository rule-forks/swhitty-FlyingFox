import Foundation

#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#endif

/// A client of the server over its socket, which sends the bytes as they are and reads the bytes that come back.
struct Client: ~Copyable {
    private let descriptor: Int32

    struct Failure: Error {
        let step: String
    }

    init(path: String) throws {
        #if canImport(Glibc)
        descriptor = socket(AF_UNIX, Int32(SOCK_STREAM.rawValue), 0)
        #else
        descriptor = socket(AF_UNIX, SOCK_STREAM, 0)
        #endif
        guard descriptor >= 0 else { throw Failure(step: "socket") }
        #if canImport(Darwin)
        // a write to a socket the server has closed is an error, not the end of the process
        var ignored: Int32 = 1
        setsockopt(descriptor, SOL_SOCKET, SO_NOSIGPIPE, &ignored, socklen_t(MemoryLayout<Int32>.size))
        #endif
        var address = sockaddr_un()
        address.sun_family = sa_family_t(AF_UNIX)
        withUnsafeMutableBytes(of: &address.sun_path) { space in
            space.copyBytes(from: path.utf8.prefix(space.count - 1))
        }
        let connected = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                connect(descriptor, $0, socklen_t(MemoryLayout<sockaddr_un>.size))
            }
        }
        guard connected == 0 else { throw Failure(step: "connect") }
        // only a guard against a hang: every answer the program waits for is one the server sends
        var limit = timeval(tv_sec: 12, tv_usec: 0)
        setsockopt(descriptor, SOL_SOCKET, SO_RCVTIMEO, &limit, socklen_t(MemoryLayout<timeval>.size))
    }

    deinit { close(descriptor) }

    func send(_ bytes: [UInt8]) {
        bytes.withUnsafeBytes { all in
            var sent = 0
            while sent < all.count {
                #if canImport(Glibc)
                let written = Glibc.send(descriptor, all.baseAddress! + sent, all.count - sent, Int32(MSG_NOSIGNAL))
                #else
                let written = Darwin.send(descriptor, all.baseAddress! + sent, all.count - sent, 0)
                #endif
                // the server may have closed already, which its answer then shows
                if written <= 0 { return }
                sent += written
            }
        }
    }

    func finishSending() { shutdown(descriptor, Int32(SHUT_WR)) }

    /// The next bytes, or nil at the end.
    func receive() -> [UInt8]? {
        var buffer = [UInt8](repeating: 0, count: 65536)
        let count = buffer.withUnsafeMutableBytes { recv(descriptor, $0.baseAddress, $0.count, 0) }
        if count == 0 { return nil }
        if count < 0 { return errno == ECONNRESET ? nil : Array("<no answer>".utf8) }
        return Array(buffer[0..<count])
    }

    func receiveAll(after received: [UInt8] = []) -> [UInt8] {
        var all = received
        while let more = receive() {
            all += more
            if more.elementsEqual("<no answer>".utf8) { break }
        }
        return all
    }
}
