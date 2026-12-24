import IETF_RFC
import IETF_RFC_3986
import IETF_RFC_9110

struct ASCIIBytes: ~Copyable, ~Escapable {

    private var bytes: Span<UInt8>

    @_lifetime(copy bytes)
    init(_ bytes: Span<UInt8>) {
        self.bytes = bytes
    }
}

extension ASCIIBytes {

    var isEmpty: Bool { bytes.isEmpty }
    var count: Int { bytes.count }
    var first: UInt8? { bytes.isEmpty ? nil : bytes[0] }

    var isASCII: Bool {
        for index in bytes.indices where bytes[index] >= 0x80 {
            return false
        }
        return true
    }

    func contains(_ byte: UInt8) -> Bool {
        for index in bytes.indices where bytes[index] == byte {
            return true
        }
        return false
    }

    func contains(_ set: CharacterSet) -> Bool {
        for index in bytes.indices where set.contains(bytes[index]) {
            return true
        }
        return false
    }

    func equalsIgnoringCase(_ token: String) -> Bool {
        var index = 0
        for byte in token.utf8 {
            guard index < bytes.count, ASCII.lowercased(bytes[index]) == byte else {
                return false
            }
            index += 1
        }
        return index == bytes.count
    }

    @_lifetime(self: copy self)
    mutating func read(_ byte: UInt8) -> Bool {
        guard first == byte else { return false }
        bytes = bytes.extracting(1...)
        return true
    }

    @_lifetime(copy self)
    mutating func readPrefix(of set: CharacterSet) -> ASCIIBytes {
        var end = 0
        while end < bytes.count, set.contains(bytes[end]) {
            end += 1
        }
        return split(at: end, droppingSeparator: false)
    }

    @_lifetime(copy self)
    mutating func readLine(allowingUnterminated: Bool = false) -> ASCIIBytes? {
        readElement(separatedBy: .lineFeed, allowingUnterminated: allowingUnterminated)
    }

    @_lifetime(copy self)
    mutating func readElement(separatedBy separator: UInt8) -> ASCIIBytes? {
        readElement(separatedBy: separator, allowingUnterminated: true)
    }

    @_lifetime(copy self)
    private mutating func readElement(separatedBy separator: UInt8, allowingUnterminated: Bool) -> ASCIIBytes? {
        var end = 0
        while end < bytes.count {
            if bytes[end] == separator {
                return split(at: end, droppingSeparator: true)
            }
            end += 1
        }
        guard allowingUnterminated, end > 0 else { return nil }
        return split(at: end, droppingSeparator: false)
    }

    @_lifetime(copy self)
    private mutating func split(at index: Int, droppingSeparator: Bool) -> ASCIIBytes {
        let prefix = bytes.extracting(0..<index)
        bytes = bytes.extracting((droppingSeparator ? index + 1 : index)...)
        return ASCIIBytes(prefix)
    }

    @_lifetime(self: copy self)
    mutating func removeLast(_ byte: UInt8) {
        guard !bytes.isEmpty, bytes[bytes.count - 1] == byte else { return }
        bytes = bytes.extracting(0..<(bytes.count - 1))
    }

    @_lifetime(self: copy self)
    mutating func trimPrefix(_ set: CharacterSet) {
        var start = 0
        while start < bytes.count, set.contains(bytes[start]) {
            start += 1
        }
        bytes = bytes.extracting(start...)
    }

    @_lifetime(self: copy self)
    mutating func trim(_ set: CharacterSet) {
        trimPrefix(set)
        var end = bytes.count
        while end > 0, set.contains(bytes[end - 1]) {
            end -= 1
        }
        bytes = bytes.extracting(0..<end)
    }

    func makeString() throws -> String {
        let string = makeRepairedString()
        guard isASCII || bytes.withUnsafeBufferPointer({ string.utf8.elementsEqual($0) }) else {
            throw AsyncSequenceError("Invalid String Conversion")
        }
        return string
    }

    func makeRepairedString() -> String {
        bytes.withUnsafeBufferPointer { String(decoding: $0, as: UTF8.self) }
    }
}
