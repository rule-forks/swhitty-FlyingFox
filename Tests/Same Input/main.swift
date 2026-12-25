import FlyingFox

Same(
    make: Request.init,
    show: \.text,
    operations: [
        ("make a request from a target", { try Reading.target($0) }),
        ("find the file of a path", { try Reading.file($0) }),
        ("serve the bytes of a request", { try Reading.wire($0) }),
        ("answer a WebSocket handshake", { try Reading.handshake($0) }),
        ("echo WebSocket frames", { try Reading.frames($0) }),
        ("read WebSocket messages", { try Reading.messages($0) }),
        ("write close frames", { try Reading.closing($0) }),
        ("list the named values", { try Reading.named($0) }),
    ]
).run()
