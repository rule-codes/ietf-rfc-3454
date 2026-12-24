// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-3454",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 3454", targets: ["IETF RFC 3454"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/unicode-normalization", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
    ],
    targets: [
        .target(
            name: "IETF RFC 3454",
            dependencies: [
                .product(name: "Product Macro", package: "product"),
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "Unicode Normalization", package: "unicode-normalization"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 3454 Tests",
            dependencies: [
                .target(name: "IETF RFC 3454")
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
