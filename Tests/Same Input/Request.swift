import Foundation

/// One input: a path, a request on the wire, a handshake, WebSocket frames, a close code, or the named values.
struct Request {
    enum Kind {
        case path(String, mount: String)
        case wire([UInt8])
        case status(Int)
        case handshake(method: String, headers: [(String, String)])
        /// Frames of a client, each with its own mask, sent to a handler that echoes them.
        case frames([Frame])
        /// Frames of one message or one control frame, sent to the message handler.
        case messages([Frame])
        case closing(code: UInt16, reason: String)
        case named
    }

    struct Frame {
        var first: UInt8
        var mask: [UInt8]?
        var payload: [UInt8]

        var bytes: [UInt8] {
            var bytes = [first]
            let bit: UInt8 = mask == nil ? 0 : 0x80
            switch payload.count {
            case 0...125:
                bytes.append(bit | UInt8(payload.count))
            case 126...0xFFFF:
                bytes += [bit | 126, UInt8(payload.count >> 8), UInt8(payload.count & 0xFF)]
            default:
                bytes.append(bit | 127)
                for shift in stride(from: 56, through: 0, by: -8) { bytes.append(UInt8((payload.count >> shift) & 0xFF)) }
            }
            guard let mask else { return bytes + payload }
            bytes += mask
            for (index, byte) in payload.enumerated() { bytes.append(byte ^ mask[index % 4]) }
            return bytes
        }
    }

    var kind: Kind

    var text: String {
        switch kind {
        case .path(let path, let mount): "path \(path.debugDescription) under \(mount.debugDescription)"
        case .wire(let bytes): "wire \(String(decoding: bytes, as: UTF8.self).debugDescription) \(bytes.filter { $0 > 126 })"
        case .status(let code): "status \(code)"
        case .handshake(let method, let headers): "handshake \(method) \(headers)"
        case .frames(let frames), .messages(let frames):
            frames.map { "frame \($0.first) mask \($0.mask ?? []) length \($0.payload.count) \($0.payload.prefix(24))" }.joined(separator: "; ")
        case .closing(let code, let reason): "close \(code) \(reason.debugDescription)"
        case .named: "named values"
        }
    }

    init(kind: Kind) { self.kind = kind }

    init(_ random: inout Random) {
        switch random.number(1...100) {
        case 1...30: kind = .path(Self.path(&random), mount: random.pick(["", "", "/", "/", "/a", "a/", "/files", "//a//"]))
        case 31...55: kind = .wire(Self.wire(&random))
        case 56...63: kind = .status(random.number(0...999))
        case 64...72: kind = Self.handshake(&random)
        case 73...84: kind = .frames((0..<random.number(1...4)).map { _ in Self.frame(&random) })
        case 85...94: kind = .messages(Self.messages(&random))
        case 95...99: kind = .closing(code: Self.code(&random), reason: random.pick(["", "bye", "Going Away", "é€𝄞", " "]))
        default: kind = .named
        }
    }

    static let segments = [
        "a", "b", "secret", "root", "index.html", "files", "", "", ".", "..", "...", "%2e", "%2E", "%2e%2e", ".%2E", "%2e.",
        "%2f", "%2F", "..%2f", "%5c", "..%5c", "\\", "..\\", "a%20b", "a b", "%", "%zz", "%0", "%00", "%25", "%252e%252e",
        "é", "%c3%a9", "%C3%28", "%ff", ";", "a;x", ":", "a:b", "@", "#", "[", "]", "{", "}", "<", "|", "^", "`", "\"", "'",
        "-", "~", "_", "!", "$", "&", "(", ")", "*", "+", ",", "=", "..;", "%3f", "%23", "..%00", "secretfolder",
    ]

    static func path(_ random: inout Random) -> String {
        // half of the paths are made of names the folder holds, so that they lead to a file
        if random.chance(50) {
            var path = random.pick(["/", "/", "/a/", "/files/", "//", ""])
            let count = random.number(1...4)
            for index in 0..<count {
                path += random.pick(["a", "b", "a", "b", "index.html", "secret", "rootsecret", "root", "files", "secretfolder", "é", "%c3%a9", "a%20b", "a;x", "...", "%252e%252e", "..", ".", "%2e%2e", "%2E.", "..%2f", "%2f..", "%5c..", ""])
                if index < count - 1 { path += random.pick(["/", "/", "/", "//", "%2f", "%2F", "\\", "%5c"]) }
            }
            return path + (random.chance(10) ? "/" : "")
        }
        var path = random.chance(90) ? "/" : ""
        if random.chance(10) { path += random.pick(["/", "//", "\\"]) }
        let count = random.number(0...6)
        for index in 0..<count {
            path += random.chance(85) ? random.pick(segments) : String(UnicodeScalar(UInt8(random.number(33...126))))
            if index < count - 1 || random.chance(20) { path += random.chance(92) ? "/" : "//" }
        }
        return path
    }

    static let names = [
        "Host", "Connection", "Upgrade", "Content-Type", "Content-Length", "transfer-encoding", "Cookie", "Set-Cookie",
        "Range", "If-None-Match", "Sec-WebSocket-Key", "X-Forwarded-For", "X-a_b.c~d!e#f$g%h&i'j*k+l^m`n|o",
    ]

    static func wire(_ random: inout Random) -> [UInt8] {
        let method = random.pick(["GET", "POST", "PUT", "HEAD", "DELETE", "OPTIONS", "get", "PATCH", "X-1", "G{T", ""])
        var target = path(&random)
        if random.chance(30) { target += "?" + random.pick(["", "a=1", "a=1&a=2", "q=fish%26chips", "a", "=b", "?", "a=%zz", "x[]=1"]) }
        var bytes = Array("\(method) \(target) \(random.pick(["HTTP/1.1", "HTTP/1.1", "HTTP/1.0", "HTTP/9", ""]))\r\n".utf8)
        for _ in 0..<random.number(0...4) {
            var name = Array(random.pick(names).utf8)
            if random.chance(35) {
                // one byte of every value, at any place in the name
                let place = random.number(0...name.count)
                let byte = UInt8(random.number(0...255))
                if random.chance(50), place < name.count { name[place] = byte } else { name.insert(byte, at: place) }
            }
            var value = Array(random.pick(["x", "keep-alive", "upgrade", "  y  ", "", "a, b", "é"]).utf8)
            if random.chance(15) { value.insert(UInt8(random.number(0...255)), at: random.number(0...value.count)) }
            bytes += name + Array(random.pick([": ", ":", " : ", ""]).utf8) + value + Array("\r\n".utf8)
        }
        if random.chance(20) {
            let body = String(repeating: "b", count: random.number(0...40))
            let length = random.chance(75) ? "\(body.utf8.count)" : random.pick(["-1", "x", "999", "+3"])
            bytes += Array("Content-Length: \(length)\r\n\r\n\(body)".utf8)
        } else {
            bytes += Array((random.chance(92) ? "\r\n" : "").utf8)
        }
        return bytes
    }

    static func handshake(_ random: inout Random) -> Kind {
        var key = Data((0..<(random.chance(75) ? 16 : random.number(0...33))).map { _ in UInt8(random.number(0...255)) })
            .base64EncodedString()
        if random.chance(20), !key.isEmpty {
            var characters = Array(key)
            characters[random.number(0...(characters.count - 1))] = random.pick(Array("A=+/-_ é!"))
            key = String(characters)
        }
        var headers = [
            ("Host", "localhost"), ("Upgrade", random.pick(["websocket", "WebSocket", "websockets", "h2c"])),
            ("Connection", random.pick(["Upgrade", "upgrade", "keep-alive, Upgrade", "close", "Upgraded"])),
            ("Sec-WebSocket-Key", key), ("Sec-WebSocket-Version", random.pick(["13", "13", "8", " 13", "14"])),
        ]
        if random.chance(25) { headers.remove(at: random.number(0...(headers.count - 1))) }
        return .handshake(method: random.pick(["GET", "GET", "GET", "POST"]), headers: headers)
    }

    static let codes: [UInt16] = [
        0, 999, 1000, 1001, 1002, 1003, 1004, 1005, 1006, 1007, 1008, 1009, 1010, 1011, 1012, 1013, 1014, 1015, 1016,
        1999, 2999, 3000, 3999, 4000, 4999, 5000, 32767, 32768, 65535,
    ]

    static func code(_ random: inout Random) -> UInt16 {
        random.chance(35) ? random.pick(codes) : random.chance(60) ? UInt16(random.number(900...5100)) : UInt16(random.number(0...65535))
    }

    static func mask(_ random: inout Random) -> [UInt8] {
        random.chance(10) ? [0, 0, 0, 0] : (0..<4).map { _ in UInt8(random.number(0...255)) }
    }

    static func length(_ random: inout Random) -> Int {
        switch random.number(1...100) {
        case 1...70: random.number(0...40)
        case 71...90: random.number(100...140)
        case 91...96: random.number(1000...1040)
        case 97...99: random.number(16380...16390)
        default: random.number(65530...65545)
        }
    }

    static func frame(_ random: inout Random) -> Frame {
        let opcode = UInt8(random.number(0...15))
        let flags = UInt8(random.chance(85) ? 8 : random.number(0...15))
        let fill = UInt8(random.number(0...255))
        var payload = [UInt8](repeating: fill, count: length(&random))
        for index in payload.indices.prefix(64) { payload[index] = UInt8(random.number(0...255)) }
        return Frame(first: flags << 4 | opcode, mask: random.chance(92) ? mask(&random) : nil, payload: payload)
    }

    /// One message or control frame, which is what the message handler answers in a fixed order.
    static func messages(_ random: inout Random) -> [Frame] {
        let text = Array(random.pick(["", "hello", "é€𝄞", String(repeating: "x", count: 200)]).utf8)
        let bytes = random.chance(20) ? text + [0xFF] : text
        func frame(_ first: UInt8, _ payload: [UInt8], _ random: inout Random) -> Frame {
            Frame(first: first, mask: random.chance(95) ? mask(&random) : nil, payload: payload)
        }
        switch random.number(1...10) {
        case 1...4:
            var close: [UInt8] = []
            if random.chance(85) {
                let code = code(&random)
                close = [UInt8(code >> 8), UInt8(code & 0xFF)]
                if random.chance(50) { close += bytes }
                if random.chance(5) { close = [close[0]] }
                if random.chance(5) { close += [UInt8](repeating: 0x61, count: 130) }
            }
            return [frame(0x88, close, &random)]
        case 5, 6:
            let opcode = UInt8(random.number(0...15))
            return [frame(random.chance(80) ? 0x80 | opcode : opcode, bytes, &random)]
        case 7:
            return [frame(random.chance(80) ? 0x89 : 0x09, [UInt8](repeating: 7, count: random.number(0...130)), &random)]
        default:
            let cut = random.number(0...bytes.count)
            let opcode: UInt8 = random.chance(70) ? 1 : random.pick([2, 8, 9])
            let next: UInt8 = random.chance(85) ? 0x80 : random.pick([0x81, 0x00, 0x88])
            return [frame(opcode, Array(bytes[..<cut]), &random), frame(next, Array(bytes[cut...]), &random)]
        }
    }
}
