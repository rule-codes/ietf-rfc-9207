// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-9207",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 9207", targets: ["IETF RFC 9207"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6749", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 9207",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "IETF RFC 6749", package: "ietf-rfc-6749"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 9207 Tests",
            dependencies: [
                .target(name: "IETF RFC 9207")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
