//
//  HTTPStatusCode.swift
//  FlyingFox
//
//  Created by Simon Whitty on 13/02/2022.
//  Copyright © 2022 Simon Whitty. All rights reserved.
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

import Byte
import IETF_RFC
import IETF_RFC_9110
import IETF_RFC_9110_Additional_Status_Codes

public struct HTTPStatusCode: Sendable, Hashable {
    public var code: Int
    public var phrase: String

    public init(_ code: Int, phrase: String) {
        self.code = code
        self.phrase = phrase
    }
}

extension HTTPStatusCode {

    public static let `continue` = HTTPStatusCode(.continue)
    public static let switchingProtocols = HTTPStatusCode(.switchingProtocols)
    public static let earlyHints = HTTPStatusCode(.earlyHints, .earlyHints)

    public static let ok = HTTPStatusCode(.ok)
    public static let created = HTTPStatusCode(.created)
    public static let accepted = HTTPStatusCode(.accepted)
    public static let nonAuthoritativeInformation = HTTPStatusCode(.nonAuthoritativeInformation)
    public static let noContent = HTTPStatusCode(.noContent)
    public static let resetContent = HTTPStatusCode(.resetContent)
    public static let partialContent = HTTPStatusCode(.partialContent)

    public static let multipleChoice = HTTPStatusCode(300, phrase: "Multiple Choice")
    public static let movedPermanently = HTTPStatusCode(.movedPermanently)
    public static let found = HTTPStatusCode(.found)
    public static let seeOther = HTTPStatusCode(.seeOther)
    public static let notModified = HTTPStatusCode(.notModified)
    public static let useProxy = HTTPStatusCode(.useProxy)
    public static let unused = HTTPStatusCode(306, phrase: "unused")
    public static let temporaryRedirect = HTTPStatusCode(.temporaryRedirect)
    public static let permanentRedirect = HTTPStatusCode(.permanentRedirect)

    public static let badRequest = HTTPStatusCode(.badRequest)
    public static let unauthorized = HTTPStatusCode(.unauthorized)
    public static let paymentRequired = HTTPStatusCode(.paymentRequired)
    public static let forbidden = HTTPStatusCode(.forbidden)
    public static let notFound = HTTPStatusCode(.notFound)
    public static let methodNotAllowed = HTTPStatusCode(.methodNotAllowed)
    public static let notAcceptable = HTTPStatusCode(.notAcceptable)
    public static let proxyAuthenticationRequired = HTTPStatusCode(.proxyAuthenticationRequired)
    public static let requestTimeout = HTTPStatusCode(.requestTimeout)
    public static let conflict = HTTPStatusCode(.conflict)
    public static let gone = HTTPStatusCode(.gone)
    public static let lengthRequired = HTTPStatusCode(.lengthRequired)
    public static let preconditionFailed = HTTPStatusCode(.preconditionFailed)
    public static let payloadTooLarge = HTTPStatusCode(413, phrase: "Payload Too Large")
    public static let uriTooLong = HTTPStatusCode(.uriTooLong)
    public static let unsupportedMediaType = HTTPStatusCode(.unsupportedMediaType)
    public static let rangeNotSatisfiable = HTTPStatusCode(.rangeNotSatisfiable)
    public static let expectationFailed = HTTPStatusCode(.expectationFailed)
    public static let teapot = HTTPStatusCode(418, phrase: "I'm a teapot")
    public static let misdirectedRequest = HTTPStatusCode(.misdirectedRequest)
    public static let unprocessableContent = HTTPStatusCode(.unprocessableContent)
    public static let locked = HTTPStatusCode(423, phrase: "Locked")
    public static let failedDependency = HTTPStatusCode(424, phrase: "Failed Dependency")
    public static let tooEarly = HTTPStatusCode(.tooEarly, .tooEarly)
    public static let upgradeRequired = HTTPStatusCode(.upgradeRequired)
    public static let preconditionRequired = HTTPStatusCode(.preconditionRequired, .preconditionRequired)
    public static let tooManyRequests = HTTPStatusCode(.tooManyRequests, .tooManyRequests)
    public static let requestHeaderFieldsTooLarge = HTTPStatusCode(.requestHeaderFieldsTooLarge, .requestHeaderFieldsTooLarge)
    public static let unavailableForLegalReasons = HTTPStatusCode(.unavailableForLegalReasons, .unavailableForLegalReasons)

    public static let internalServerError = HTTPStatusCode(.internalServerError)
    public static let notImplemented = HTTPStatusCode(.notImplemented)
    public static let badGateway = HTTPStatusCode(.badGateway)
    public static let serviceUnavailable = HTTPStatusCode(.serviceUnavailable)
    public static let gatewayTimeout = HTTPStatusCode(.gatewayTimeout)
    public static let httpVersionNotSupported = HTTPStatusCode(.httpVersionNotSupported)
    public static let variantAlsoNegotiates = HTTPStatusCode(506, phrase: "Variant Also Negotiates")
    public static let notExtended = HTTPStatusCode(510, phrase: "Not Extended")
    public static let networkAuthenticationRequired = HTTPStatusCode(.networkAuthenticationRequired, .networkAuthenticationRequired)
}

extension HTTPStatusCode {

    init(_ status: IETF.RFC.`9110`.Status, _ reason: IETF.RFC.`9110`.Status.Reason) {
        self.init(status.code, phrase: String(decoding: reason.bytes.lazy.map(\.bitPattern), as: UTF8.self))
    }

    init(_ status: IETF.RFC.`9110`.Status) {
        guard let phrase = IETF.RFC.`9110`.Status.Reason.phrase(status) else {
            preconditionFailure("RFC 9110 has no phrase for \(status)")
        }
        self.init(status.code, phrase: phrase)
    }
}
