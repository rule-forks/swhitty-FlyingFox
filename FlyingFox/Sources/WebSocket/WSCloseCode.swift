//
//  WSCloseCode.swift
//  FlyingFox
//
//  Created by Simon Whitty on 04/03/2025.
//  Copyright © 2025 Simon Whitty. All rights reserved.
//
//  Distributed under the permissive MIT license
//  Get the latest version from here:
//
//  https://github.com/swhitty/FlyingFox
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in all
//  copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
//  SOFTWARE.
//

import Foundation
import IETF_RFC
import IETF_RFC_6455

public struct WSCloseCode: Sendable, Hashable {
    public var code: UInt16
    public var reason: String

    public init(_ code: UInt16) {
        self.code = code
        self.reason = ""
    }
    public init(_ code: UInt16, reason: String) {
        self.code = code
        self.reason = reason
    }
}

extension WSCloseCode {

    public static let normalClosure = WSCloseCode(.normalClosure)
    public static let goingAway = WSCloseCode(.goingAway, reason: "Going Away")
    public static let protocolError = WSCloseCode(.protocolError, reason: "Protocol Error")
    public static let unsupportedData = WSCloseCode(.unsupportedData, reason: "Unsupported Data")
    public static let noStatusReceived = WSCloseCode(.noStatusReceived, reason: "No Status Received")
    public static let abnormalClosure = WSCloseCode(.abnormalClosure, reason: "Abnormal Closure")
    public static let invalidFramePayload = WSCloseCode(.invalidPayloadData, reason: "Invalid Frame Payload")
    public static let policyViolation = WSCloseCode(.policyViolation, reason: "Policy Violation")
    public static let messageTooBig = WSCloseCode(.messageTooLarge, reason: "Message Too Big")
    public static let mandatoryExtensionMissing = WSCloseCode(.mandatoryExtension, reason: "Mandatory Extension Missing")
    public static let internalServerError = WSCloseCode(.internalError, reason: "Internal Server Error")
    public static let serviceRestart = WSCloseCode(1012, reason: "Service Restart")
    public static let tryAgainLater = WSCloseCode(1013, reason: "Try Again Later")
    public static let badGateway = WSCloseCode(1014, reason: "Bad Gateway")
    public static let tlsHandshakeFailure = WSCloseCode(.tlsHandshakeFailed, reason: "TLS Handshake Failure")
}

extension WSCloseCode {

    init(_ code: IETF.RFC.`6455`.CloseCode, reason: String = "") {
        self.init(code.rawValue, reason: reason)
    }
}
