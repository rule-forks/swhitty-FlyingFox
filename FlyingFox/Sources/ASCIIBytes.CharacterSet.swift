import IETF_RFC
import IETF_RFC_3986
import IETF_RFC_9110

extension ASCIIBytes {

    struct CharacterSet {
        private var low: UInt64
        private var high: UInt64

        private init(low: UInt64, high: UInt64) {
            self.low = low
            self.high = high
        }

        private init(where accepts: (UInt8) -> Bool) {
            self.init(low: 0, high: 0)
            for bit in UInt8(0)..<64 {
                if accepts(bit) { low |= 1 << UInt64(bit) }
                if accepts(64 + bit) { high |= 1 << UInt64(bit) }
            }
        }

        func contains(_ byte: UInt8) -> Bool {
            guard byte < 128 else { return false }
            return ((byte < 64 ? low : high) >> UInt64(byte & 63)) & 1 == 1
        }

        static let token = CharacterSet(where: IETF.RFC.`9110`.Token.isTchar)

        static let unreserved = CharacterSet(where: IETF.RFC.`3986`.Grammar.isUnreserved)

        static var optionalWhitespace: CharacterSet {
            CharacterSet(low: 0x0000_0001_0000_0200, high: 0)
        }

        static var whitespace: CharacterSet {
            CharacterSet(low: 0x0000_0001_0000_3E00, high: 0)
        }

        static var fieldValueControl: CharacterSet {
            CharacterSet(low: 0x0000_0000_FFFF_FDFF, high: 0x8000_0000_0000_0000)
        }
    }
}
