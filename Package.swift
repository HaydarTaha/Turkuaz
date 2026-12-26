// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Turkuaz",
    platforms: [.iOS(.v15), .macOS(.v12), .tvOS(.v15), .watchOS(.v8), .visionOS(.v1)],
    products: [
        .library(name: "Turkuaz", targets: ["Turkuaz"])
    ],
    targets: [
        .target(name: "Turkuaz"),
        .testTarget(name: "TurkuazTests", dependencies: ["Turkuaz"]),
    ]
)
