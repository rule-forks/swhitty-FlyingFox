import FlyingFox
import Foundation
import Testing

@Suite
struct `HTTPRequest.Path Tests` {
    @Test(arguments: [
        ("/a/b/../c/./d", "/a/c/d"),
        ("/../a", "/a"),
        ("/a/..", "/"),
        ("/a/%2e%2e/b", "/b"),
        ("/a;b=1/../c", "/c"),
        ("/%E2%82%AC/x", "/\u{20AC}/x"),
    ])
    func `a target's path loses its dot segments and its percent encoding`(target: String, expected: String) {
        let request = HTTPRequest(
            method: .GET,
            version: .http11,
            target: .init(path: target, query: ""),
            headers: [:],
            body: .init(data: .init())
        )
        #expect(request.path == expected)
    }
}
