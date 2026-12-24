import FlyingFox
import Testing

@Suite
struct `WSCloseCode Tests` {
    @Test(arguments: [
        (WSCloseCode.normalClosure, 1000, ""),
        (.goingAway, 1001, "Going Away"),
        (.protocolError, 1002, "Protocol Error"),
        (.unsupportedData, 1003, "Unsupported Data"),
        (.noStatusReceived, 1005, "No Status Received"),
        (.abnormalClosure, 1006, "Abnormal Closure"),
        (.invalidFramePayload, 1007, "Invalid Frame Payload"),
        (.policyViolation, 1008, "Policy Violation"),
        (.messageTooBig, 1009, "Message Too Big"),
        (.mandatoryExtensionMissing, 1010, "Mandatory Extension Missing"),
        (.internalServerError, 1011, "Internal Server Error"),
        (.serviceRestart, 1012, "Service Restart"),
        (.tryAgainLater, 1013, "Try Again Later"),
        (.badGateway, 1014, "Bad Gateway"),
        (.tlsHandshakeFailure, 1015, "TLS Handshake Failure"),
    ])
    func `a close code has the original's number and reason`(value: WSCloseCode, code: UInt16, reason: String) {
        #expect(value.code == code)
        #expect(value.reason == reason)
    }
}
