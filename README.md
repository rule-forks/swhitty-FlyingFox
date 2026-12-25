# swhitty-FlyingFox

Building this package gives a work under the AGPL 3.0 (`LICENSE`) or under rule.codes' commercial licence, sold at https://rule.codes.

A fork of `swhitty/FlyingFox`. Not affiliated with `swhitty`.

The API of Simon Whitty's [FlyingFox](https://github.com/swhitty/FlyingFox) 0.29.0, over rule.codes' [ietf-rfc-9110](https://github.com/rule-codes/ietf-rfc-9110), [ietf-rfc-6455](https://github.com/rule-codes/ietf-rfc-6455), [ietf-rfc-3986](https://github.com/rule-codes/ietf-rfc-3986) and [nist-fips-180](https://github.com/rule-codes/nist-fips-180).

Code that is written against the original builds against this package when its manifest changes the lines below. The modules are still `FlyingFox` and `FlyingSocks`, and the original's own tests pass against it, unchanged.

Most of the code is the original's. Its public API hands out its own sockets, pools, event queues and handlers, and its users write their own. rule.codes' [http-server](https://github.com/rule-codes/http-server) and [websocket](https://github.com/rule-codes/websocket) have another model, so they do not stand beneath it. What the standards state comes from rule.codes.

| The original's name | What gives it here |
|---|---|
| `Sec-WebSocket-Accept` in the answer of `WebSocketHTTPHandler` | the GUID of ietf-rfc-6455 and `SHA1` of nist-fips-180, on every platform |
| `WSCloseCode`, `WSFrame.Opcode` | the original's types; the numbers that RFC 6455 gives, and which codes a close frame may hold, come from ietf-rfc-6455 |
| The mask of a `WSFrame` | `MaskingKey` of ietf-rfc-6455 |
| `HTTPStatusCode` | the original's type; codes and phrases come from ietf-rfc-9110 and its additional status codes. The original's own phrases for 300, 306 and 413 stay, and 418, 423, 424, 506 and 510 are its own too |
| `HTTPMethod`, `HTTPHeader` | the original's types; the names come from ietf-rfc-9110 and ietf-rfc-6455 |
| Which bytes a header's name and an unreserved path may hold | ietf-rfc-9110 and ietf-rfc-3986 |
| `HTTPRequest.path` | the dot segments are removed by ietf-rfc-3986, and the encoded ones by the original's code |
| `HTTPServer`, `HTTPClient`, the handlers, routes, JSON patterns, tunnels, the reading and writing of HTTP messages and WebSocket frames | the original's code |
| `FlyingSocks` | the original's code, over the system's calls |

```swift
// The original
.package(url: "https://github.com/swhitty/FlyingFox.git", .upToNextMajor(from: "0.29.0"))
.product(name: "FlyingFox", package: "FlyingFox")

// This fork
.package(url: "https://github.com/rule-forks/swhitty-FlyingFox", branch: "main")
.product(name: "FlyingFox", package: "swhitty-FlyingFox")
```

`FlyingSocks` changes in the same way.

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. A target that takes the original by the name `"FlyingFox"` alone also changes to `.product(…)` as above.

Where another dependency still takes the original, the root package also sets a mirror, with the original's URL exactly as that dependency writes it, `.git` included:

```sh
swift package config set-mirror --original https://github.com/swhitty/FlyingFox.git --mirror https://github.com/rule-forks/swhitty-FlyingFox
```

Delete a `Package.resolved` that still pins the original: with it SwiftPM keeps the original's version. A dependency that names a version of the original then takes this fork's `main` as well, because the root package names that branch. A scratch package on Linux with Swift 6.4.4 proved these lines on 24 December 2026: with the mirror it builds, serves requests and answers a WebSocket handshake as it does with the original, and without it SwiftPM refuses two packages with the same modules.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27. Windows, Android and the static Linux SDK are not checked.

The fork's own tests, in `Fork Tests`, cover what the original's tests do not reach: the accept value of RFC 6455's example, the numbers and reasons of the close codes, and the path of a request.

`Tests/Same Input` gives this package and the original the same input from a stated seed, beyond those tests: paths and the files they lead to, request bytes, status codes, WebSocket handshakes, frames and close codes. `rule codes fork input` compares what comes out, and this fork's check runs it on Linux and macOS.

No rule.codes package depends on this one.

## License

This package's own code is under AGPL 3.0 only, in `LICENSE`. rule.codes sells a commercial licence for it at https://rule.codes. The names, the tests and the code marked above as the original's are Simon Whitty's, under the MIT licence in `LICENSE-MIT`. `CSystemLinux` comes from the Swift System project, under Apache 2.0 with the Runtime Library Exception, in `LICENSE-APACHE`. Each file that comes from the original keeps its header.
