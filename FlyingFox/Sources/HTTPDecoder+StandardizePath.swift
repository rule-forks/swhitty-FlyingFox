//
//  HTTPDecoder+StandardizePath.swift
//  FlyingFox
//
//  Created by Simon Whitty on 23/08/2025.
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

import FlyingSocks
import Foundation
import IETF_RFC
import IETF_RFC_3986

extension HTTPDecoder {

    static func isStandardizedPath(_ path: String) -> Bool {
        guard path != "/" else { return true }
        var previous: UInt8?
        for byte in path.utf8 {
            if previous == nil || byte == ._slash {
                guard byte == ._slash, previous != ._slash else { return false }
            } else if previous == ._slash, byte == ._dot {
                return false
            } else if !ASCIIBytes.CharacterSet.unreserved.contains(byte) {
                return false
            }
            previous = byte
        }
        return previous != nil && previous != ._slash
    }

    static func standardizePath(_ path: String) -> String? {
        standardizePath(path, fallback: false)
    }

    static func standardizePath(_ path: String, fallback: Bool) -> String? {
        guard let decoded = standardizeEncodedPath(path) else { return nil }
        guard path.utf8.contains(UInt8(ascii: "%")) else { return decoded }
        return removingDecodedDotSegments(decoded)
    }

    private static func standardizeEncodedPath(_ path: String) -> String? {
        guard let path = try? IETF.RFC.`3986`.URI.Path(path) else { return nil }
        return URL(string: IETF.RFC.`3986`.removeDotSegments(from: path).description)?.standardized.path
    }

    static func removingDecodedDotSegments(_ path: String) -> String {
        let slash = UInt8(ascii: "/")
        let isAbsolute = path.utf8.first == slash
        var output = [Substring]()
        for segment in path.utf8.split(separator: slash, omittingEmptySubsequences: false) {
            if segment.elementsEqual(".".utf8) {
                continue
            } else if segment.elementsEqual("..".utf8) {
                if output.count > (isAbsolute ? 1 : 0) {
                    output.removeLast()
                }
            } else {
                output.append(Substring(segment))
            }
        }
        let result = output.joined(separator: "/")
        return result.isEmpty && isAbsolute ? "/" : result
    }
}

extension UInt8 {
    fileprivate static var _slash: UInt8 { UInt8(ascii: "/") }
    fileprivate static var _dot: UInt8 { UInt8(ascii: ".") }
}
