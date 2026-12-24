//
//  HTTPHeader.swift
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

import IETF_RFC
import IETF_RFC_6455
import IETF_RFC_9110

public struct HTTPHeader: Sendable, RawRepresentable, Hashable {
    public var rawValue: String {
        didSet { folded = ASCII.lowercased(rawValue) }
    }

    private var folded: String

    public init(rawValue: String) {
        self.rawValue = rawValue
        self.folded = ASCII.lowercased(rawValue)
    }

    public init(_ rawValue: String) {
        self.init(rawValue: rawValue)
    }
}

extension HTTPHeader {
    public static let acceptRanges = HTTPHeader("Accept-Ranges")
    public static let authorization = HTTPHeader(.authorization)
    public static let cacheControl = HTTPHeader(.cacheControl)
    public static let cookie = HTTPHeader(.cookie)
    public static let connection = HTTPHeader(.connection)
    public static let contentDisposition = HTTPHeader("Content-Disposition")
    public static let contentEncoding = HTTPHeader(.contentEncoding)
    public static let contentLength = HTTPHeader(.contentLength)
    public static let contentRange = HTTPHeader(.contentRange)
    public static let contentType = HTTPHeader(.contentType)
    public static let date = HTTPHeader(.date)
    public static let eTag = HTTPHeader(.etag)
    public static let host = HTTPHeader(.host)
    public static let ifModifiedSince = HTTPHeader(.ifModifiedSince)
    public static let ifNoneMatch = HTTPHeader(.ifNoneMatch)
    public static let lastModified = HTTPHeader(.lastModified)
    public static let location = HTTPHeader(.location)
    public static let range = HTTPHeader(.range)
    public static let setCookie = HTTPHeader(.setCookie)
    public static let transferEncoding = HTTPHeader(.transferEncoding)
    public static let upgrade = HTTPHeader(.upgrade)
    public static let webSocketAccept = HTTPHeader(.webSocketAccept)
    public static let webSocketKey = HTTPHeader(.webSocketKey)
    public static let webSocketVersion = HTTPHeader(.webSocketVersion)
    public static let xForwardedFor = HTTPHeader("X-Forwarded-For")
}

extension HTTPHeader {

    init(_ name: IETF.RFC.`9110`.Field.Name) {
        self.init(name.rawValue)
    }
}

extension HTTPHeader {

    public func hash(into hasher: inout Hasher) {
        folded.hash(into: &hasher)
    }

    public static func == (lhs: HTTPHeader, rhs: HTTPHeader) -> Bool {
        lhs.folded == rhs.folded
    }
}
