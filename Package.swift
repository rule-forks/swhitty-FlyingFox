// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "swhitty-flyingfox",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "FlyingFox",
            targets: ["FlyingFox"]
        ),
        .library(
            name: "FlyingSocks",
            targets: ["FlyingSocks"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6455", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/nist-fips-180", branch: "main"),
    ],
    targets: [
        .target(
            name: "FlyingFox",
            dependencies: [
                .target(name: "FlyingSocks"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 6455", package: "ietf-rfc-6455"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "IETF RFC 9110 Additional Status Codes", package: "ietf-rfc-9110"),
                .product(name: "NIST FIPS 180", package: "nist-fips-180"),
                // Workaround for SwiftPM omitting dependent aliases when both Swift modules are aliased.
                .target(name: "CSystemLinux", condition: .when(platforms: [.linux, .android])),
            ],
            path: "FlyingFox/Sources"
        ),
        .target(
            name: "FlyingSocks",
            dependencies: [.target(name: "CSystemLinux", condition: .when(platforms: [.linux, .android]))],
            path: "FlyingSocks/Sources"
        ),
        .target(
            name: "CSystemLinux",
            path: "CSystemLinux"
        ),
        .testTarget(
            name: "FlyingFoxTests",
            dependencies: [.target(name: "FlyingFox")],
            path: "FlyingFox/Tests",
            resources: [
                .copy("Stubs")
            ]
        ),
        .testTarget(
            name: "FlyingSocksTests",
            dependencies: [.target(name: "FlyingSocks")],
            path: "FlyingSocks/Tests"
        ),
        .testTarget(
            name: "FlyingFox Fork Tests",
            dependencies: [.target(name: "FlyingFox")],
            path: "Fork Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .defaultIsolation(nil),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("ImmutableWeakCaptures"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableExperimentalFeature("Lifetimes"),
        ]
}
