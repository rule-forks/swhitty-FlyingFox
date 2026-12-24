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
